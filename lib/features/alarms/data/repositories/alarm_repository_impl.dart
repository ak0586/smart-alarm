import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:smart_alarm/core/services/hive_service.dart';
import 'package:smart_alarm/features/alarms/data/datasources/firestore_alarm_datasource.dart';
import 'package:smart_alarm/features/alarms/data/datasources/hive_alarm_datasource.dart';
import 'package:smart_alarm/features/alarms/data/models/alarm_model.dart';
import 'package:smart_alarm/features/alarms/domain/entities/alarm_entity.dart';
import 'package:smart_alarm/features/alarms/domain/repositories/alarm_repository.dart';
import 'package:uuid/uuid.dart';

/// Offline-first alarm repository.
///
/// Write path:
///   1. Always write to Hive immediately.
///   2. Attempt Firestore write; on failure, enqueue to pendingSyncBox.
///
/// Read path:
///   Merge Hive stream (instant) + Firestore stream (when online).
///   Firestore snapshot wins on conflict (overwrites Hive cache).
class AlarmRepositoryImpl implements AlarmRepository {
  AlarmRepositoryImpl({
    required FirestoreAlarmDataSource firestoreSource,
    required HiveAlarmDataSource hiveSource,
  })  : _firestoreSource = firestoreSource,
        _hiveSource = hiveSource;

  final FirestoreAlarmDataSource _firestoreSource;
  final HiveAlarmDataSource _hiveSource;
  final _uuid = const Uuid();

  @override
  Stream<List<AlarmEntity>> watchAlarms(String userId) async* {
    // 1. Emit cached Hive data immediately
    yield _hiveSource.getAll().map((m) => m.toEntity()).toList();

    // 2. Yield local changes indefinitely
    yield* _hiveSource
        .watch()
        .map((_) => _hiveSource.getAll().map((m) => m.toEntity()).toList());
  }

  @override
  Future<AlarmEntity> createAlarm(String userId, AlarmEntity alarm) async {
    final model = AlarmModel.fromEntity(
      alarm.copyWith(
        id: alarm.id.isEmpty ? _uuid.v4() : alarm.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    // 1. Persist locally first
    await _hiveSource.put(model);

    // 2. Try Firestore in the background (fire-and-forget/non-blocking)
    unawaited(_tryFirestoreWrite(userId, model));
    return model.toEntity();
  }

  @override
  Future<AlarmEntity> updateAlarm(String userId, AlarmEntity alarm) async {
    final model = AlarmModel.fromEntity(alarm.copyWith(updatedAt: DateTime.now()));
    await _hiveSource.put(model);
    unawaited(_tryFirestoreWrite(userId, model));
    return model.toEntity();
  }

  @override
  Future<void> deleteAlarm(String userId, String alarmId) async {
    await _hiveSource.delete(alarmId);
    unawaited(_firestoreSource.deleteAlarm(userId, alarmId).then((_) {
      debugPrint('[AlarmRepository] Remote delete succeeded for $alarmId');
    }).catchError((Object e) {
      debugPrint('[AlarmRepository] Remote delete failed, queuing: $e');
      _enqueuePendingDelete(userId, alarmId);
    }));
  }

  @override
  Future<AlarmEntity> toggleAlarm(
    String userId,
    String alarmId, {
    required bool enabled,
  }) async {
    final existing = _hiveSource.getById(alarmId);
    if (existing == null) throw Exception('Alarm $alarmId not found locally');

    final updated = existing.copyWith(enabled: enabled, updatedAt: DateTime.now());
    await _hiveSource.put(updated);
    unawaited(_tryFirestoreWrite(userId, updated));
    return updated.toEntity();
  }

  Future<void> _tryFirestoreWrite(String userId, AlarmModel model) async {
    try {
      await _firestoreSource.setAlarm(userId, model);
      debugPrint('[AlarmRepository] Remote write succeeded for ${model.id}');
    } catch (e) {
      debugPrint('[AlarmRepository] Firestore write failed: $e. Queuing sync for ${model.id}');
      _enqueuePendingWrite(userId, model);
    }
  }

  void _enqueuePendingWrite(String userId, AlarmModel model) {
    HiveService.pendingSyncBox.put('write_${model.id}', {
      'type': 'write',
      'userId': userId,
      'data': model.toJson(),
    });
  }

  void _enqueuePendingDelete(String userId, String alarmId) {
    HiveService.pendingSyncBox.put('delete_$alarmId', {
      'type': 'delete',
      'userId': userId,
      'alarmId': alarmId,
    });
  }

  /// Called when connectivity is restored to drain the pending sync queue.
  Future<void> drainSyncQueue() async {
    final box = HiveService.pendingSyncBox;
    if (box.isEmpty) return;

    for (final key in List<dynamic>.from(box.keys)) {
      final entry = Map<String, dynamic>.from(box.get(key) as Map);
      try {
        final type = entry['type'] as String;
        final userId = entry['userId'] as String;

        if (type == 'write') {
          final model = AlarmModel.fromJson(Map<String, dynamic>.from(entry['data'] as Map));
          await _firestoreSource.setAlarm(userId, model);
        } else if (type == 'delete') {
          final alarmId = entry['alarmId'] as String;
          await _firestoreSource.deleteAlarm(userId, alarmId);
        }
        await box.delete(key);
        debugPrint('[AlarmRepository] Synced: $key');
      } catch (e) {
        debugPrint('[AlarmRepository] Sync failed for $key: $e');
      }
    }
  }

  @override
  Future<void> fetchRemoteAlarms(String userId) async {
    try {
      debugPrint('[AlarmRepository] Fetching remote alarms once from Firestore...');
      final models = await _firestoreSource.getAlarms(userId);
      await _hiveSource.putAll(models);
      debugPrint('[AlarmRepository] Successfully fetched and cached ${models.length} remote alarms.');
    } catch (e) {
      debugPrint('[AlarmRepository] Error fetching remote alarms: $e');
    }
  }
}
