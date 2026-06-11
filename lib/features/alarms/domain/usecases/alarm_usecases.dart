import 'package:smart_alarm/features/alarms/domain/entities/alarm_entity.dart';
import 'package:smart_alarm/features/alarms/domain/repositories/alarm_repository.dart';

class WatchAlarmsUseCase {
  const WatchAlarmsUseCase(this._repository);
  final AlarmRepository _repository;

  Stream<List<AlarmEntity>> call(String userId) => _repository.watchAlarms(userId);
}

class CreateAlarmUseCase {
  const CreateAlarmUseCase(this._repository);
  final AlarmRepository _repository;

  Future<AlarmEntity> call(String userId, AlarmEntity alarm) =>
      _repository.createAlarm(userId, alarm);
}

class UpdateAlarmUseCase {
  const UpdateAlarmUseCase(this._repository);
  final AlarmRepository _repository;

  Future<AlarmEntity> call(String userId, AlarmEntity alarm) =>
      _repository.updateAlarm(userId, alarm);
}

class DeleteAlarmUseCase {
  const DeleteAlarmUseCase(this._repository);
  final AlarmRepository _repository;

  Future<void> call(String userId, String alarmId) =>
      _repository.deleteAlarm(userId, alarmId);
}

class ToggleAlarmUseCase {
  const ToggleAlarmUseCase(this._repository);
  final AlarmRepository _repository;

  Future<AlarmEntity> call(
    String userId,
    String alarmId, {
    required bool enabled,
  }) =>
      _repository.toggleAlarm(userId, alarmId, enabled: enabled);
}
