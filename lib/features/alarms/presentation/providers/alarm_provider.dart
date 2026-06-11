import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_alarm/core/services/connectivity_service.dart';
import 'package:smart_alarm/core/services/notification_service.dart';
import 'package:smart_alarm/core/utils/alarm_time_utils.dart';
import 'package:smart_alarm/core/utils/firestore_helper.dart';
import 'package:smart_alarm/features/alarms/data/datasources/firestore_alarm_datasource.dart';
import 'package:smart_alarm/features/alarms/data/datasources/hive_alarm_datasource.dart';
import 'package:smart_alarm/features/alarms/data/repositories/alarm_repository_impl.dart';
import 'package:smart_alarm/features/alarms/domain/entities/alarm_entity.dart';
import 'package:smart_alarm/features/alarms/domain/repositories/alarm_repository.dart';
import 'package:smart_alarm/features/alarms/domain/usecases/alarm_usecases.dart';
import 'package:smart_alarm/features/auth/domain/entities/user_entity.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_provider.dart';

// ── Dependency wiring ─────────────────────────────────────────────────────────

final firestoreProvider = Provider<FirebaseFirestore>((ref) => firestore);

final firestoreAlarmDataSourceProvider = Provider<FirestoreAlarmDataSource>((ref) {
  return FirestoreAlarmDataSource(ref.watch(firestoreProvider));
});

final hiveAlarmDataSourceProvider = Provider<HiveAlarmDataSource>((ref) {
  return HiveAlarmDataSource();
});

final alarmRepositoryImplProvider = Provider<AlarmRepositoryImpl>((ref) {
  return AlarmRepositoryImpl(
    firestoreSource: ref.watch(firestoreAlarmDataSourceProvider),
    hiveSource: ref.watch(hiveAlarmDataSourceProvider),
  );
});

final alarmRepositoryProvider = Provider<AlarmRepository>((ref) {
  return ref.watch(alarmRepositoryImplProvider);
});

// ── Use case providers ────────────────────────────────────────────────────────

final watchAlarmsUseCaseProvider = Provider<WatchAlarmsUseCase>((ref) {
  return WatchAlarmsUseCase(ref.watch(alarmRepositoryProvider));
});

final createAlarmUseCaseProvider = Provider<CreateAlarmUseCase>((ref) {
  return CreateAlarmUseCase(ref.watch(alarmRepositoryProvider));
});

final updateAlarmUseCaseProvider = Provider<UpdateAlarmUseCase>((ref) {
  return UpdateAlarmUseCase(ref.watch(alarmRepositoryProvider));
});

final deleteAlarmUseCaseProvider = Provider<DeleteAlarmUseCase>((ref) {
  return DeleteAlarmUseCase(ref.watch(alarmRepositoryProvider));
});

final toggleAlarmUseCaseProvider = Provider<ToggleAlarmUseCase>((ref) {
  return ToggleAlarmUseCase(ref.watch(alarmRepositoryProvider));
});

// ── Alarm list stream ─────────────────────────────────────────────────────────

final alarmListStreamProvider = StreamProvider<List<AlarmEntity>>((ref) {
  final authState = ref.watch(authStateStreamProvider);
  final userId = authState.value?.uid;
  if (userId == null) return const Stream.empty();
  return ref.watch(watchAlarmsUseCaseProvider).call(userId);
});

// ── Alarm CRUD notifier ───────────────────────────────────────────────────────

final alarmCrudNotifierProvider =
    StateNotifierProvider<AlarmCrudNotifier, AsyncValue<void>>((ref) {
  return AlarmCrudNotifier(ref);
});

class AlarmCrudNotifier extends StateNotifier<AsyncValue<void>> {
  AlarmCrudNotifier(this._ref) : super(const AsyncValue.data(null));

  final Ref _ref;

  Future<void> create(AlarmEntity alarm) async {
    state = const AsyncValue.loading();
    try {
      final userId = _userId;
      final created = await _ref.read(createAlarmUseCaseProvider).call(userId, alarm);
      if (created.enabled) {
        await _ref.read(notificationServiceProvider).scheduleAlarm(
              notificationId: AlarmTimeUtils.notifId(created.id),
              alarmId: created.id,
              label: created.label,
              hour: created.hour,
              minute: created.minute,
              repeatDays: created.repeatDays,
            );
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> update(AlarmEntity alarm) async {
    state = const AsyncValue.loading();
    try {
      final updated = await _ref.read(updateAlarmUseCaseProvider).call(_userId, alarm);
      final notifSvc = _ref.read(notificationServiceProvider);
      final notifId = AlarmTimeUtils.notifId(updated.id);
      if (updated.enabled) {
        await notifSvc.scheduleAlarm(
          notificationId: notifId,
          alarmId: updated.id,
          label: updated.label,
          hour: updated.hour,
          minute: updated.minute,
          repeatDays: updated.repeatDays,
        );
      } else {
        await notifSvc.cancelAlarm(notifId);
      }
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> delete(String alarmId) async {
    state = const AsyncValue.loading();
    try {
      await _ref.read(deleteAlarmUseCaseProvider).call(_userId, alarmId);
      await _ref.read(notificationServiceProvider).cancelAlarm(AlarmTimeUtils.notifId(alarmId));
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggle(String alarmId, {required bool enabled}) async {
    try {
      final updated = await _ref.read(toggleAlarmUseCaseProvider).call(
            _userId,
            alarmId,
            enabled: enabled,
          );
      final notifSvc = _ref.read(notificationServiceProvider);
      final notifId = AlarmTimeUtils.notifId(alarmId);
      if (enabled) {
        await notifSvc.scheduleAlarm(
          notificationId: notifId,
          alarmId: updated.id,
          label: updated.label,
          hour: updated.hour,
          minute: updated.minute,
          repeatDays: updated.repeatDays,
        );
      } else {
        await notifSvc.cancelAlarm(notifId);
      }
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  String get _userId {
    final authState = _ref.read(authStateStreamProvider);
    final uid = authState.value?.uid;
    if (uid == null) throw Exception('User not authenticated');
    return uid;
  }
}

// ── Connectivity-triggered sync ───────────────────────────────────────────────

final connectivitySyncWatcherProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<bool>>(
    connectivityStreamProvider,
    (prev, next) async {
      final wasOffline = !(prev?.value ?? true);
      final isNowOnline = next.value ?? false;
      if (wasOffline && isNowOnline) {
        final userId = ref.read(authStateStreamProvider).value?.uid;
        if (userId != null) {
          await ref.read(alarmRepositoryImplProvider).drainSyncQueue();
          await ref.read(alarmRepositoryProvider).fetchRemoteAlarms(userId);
        }
      }
    },
  );

  ref.listen<AsyncValue<UserEntity?>>(
    authStateStreamProvider,
    (prev, next) async {
      final user = next.value;
      final isOnline = ref.read(connectivityStreamProvider).value ?? false;
      if (user != null && isOnline) {
        await ref.read(alarmRepositoryImplProvider).drainSyncQueue();
        await ref.read(alarmRepositoryProvider).fetchRemoteAlarms(user.uid);
      }
    },
  );

  final isOnline = ref.read(connectivityStreamProvider).value ?? false;
  final userId = ref.read(authStateStreamProvider).value?.uid;
  if (isOnline && userId != null) {
    ref.read(alarmRepositoryImplProvider).drainSyncQueue();
    ref.read(alarmRepositoryProvider).fetchRemoteAlarms(userId);
  }
});
