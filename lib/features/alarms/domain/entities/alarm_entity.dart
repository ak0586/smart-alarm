import 'package:equatable/equatable.dart';

/// Immutable domain alarm entity.
/// RepeatDays uses ISO weekday: 1=Monday, 7=Sunday.
class AlarmEntity extends Equatable {
  const AlarmEntity({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    required this.enabled,
    this.repeatDays = const [],
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String label;
  final int hour;
  final int minute;
  final bool enabled;
  final List<int> repeatDays;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  AlarmEntity copyWith({
    String? id,
    String? label,
    int? hour,
    int? minute,
    bool? enabled,
    List<int>? repeatDays,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      AlarmEntity(
        id: id ?? this.id,
        label: label ?? this.label,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        enabled: enabled ?? this.enabled,
        repeatDays: repeatDays ?? this.repeatDays,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props =>
      [id, label, hour, minute, enabled, repeatDays, createdAt, updatedAt];

  @override
  String toString() =>
      'AlarmEntity(id: $id, label: $label, hour: $hour, minute: $minute, enabled: $enabled)';
}
