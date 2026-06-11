import 'package:smart_alarm/features/alarms/domain/entities/alarm_entity.dart';

abstract class AlarmRepository {
  /// Real-time stream of alarms for the current user.
  Stream<List<AlarmEntity>> watchAlarms(String userId);

  Future<AlarmEntity> createAlarm(String userId, AlarmEntity alarm);

  Future<AlarmEntity> updateAlarm(String userId, AlarmEntity alarm);

  Future<void> deleteAlarm(String userId, String alarmId);

  Future<AlarmEntity> toggleAlarm(
    String userId,
    String alarmId, {
    required bool enabled,
  });

  Future<void> fetchRemoteAlarms(String userId);
}
