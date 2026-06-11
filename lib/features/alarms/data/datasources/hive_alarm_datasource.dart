import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_alarm/core/services/hive_service.dart';
import 'package:smart_alarm/features/alarms/data/models/alarm_model.dart';

/// Hive-based local alarm storage.
class HiveAlarmDataSource {
  Box<Map<dynamic, dynamic>> get _box => HiveService.alarmsBox;

  List<AlarmModel> getAll() {
    return _box.values
        .map((raw) => AlarmModel.fromJson(Map<String, dynamic>.from(raw)))
        .toList()
      ..sort((a, b) => (b.createdAt ?? DateTime(0)).compareTo(a.createdAt ?? DateTime(0)));
  }

  AlarmModel? getById(String id) {
    final raw = _box.get(id);
    if (raw == null) return null;
    return AlarmModel.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> put(AlarmModel model) async {
    await _box.put(model.id, model.toJson());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  Future<void> putAll(List<AlarmModel> models) async {
    final map = {for (final m in models) m.id: m.toJson()};
    await _box.putAll(map);
  }

  Stream<List<AlarmModel>> watch() =>
      _box.watch().map((_) => getAll());
}
