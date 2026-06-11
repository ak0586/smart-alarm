import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_alarm/app/constants/app_constants.dart';
import 'package:smart_alarm/features/alarms/domain/entities/alarm_entity.dart';

/// Data-layer alarm model: handles Firestore ↔ JSON ↔ Hive serialization.
/// Converts to/from domain [AlarmEntity]. Hand-written serialization — no code gen.
class AlarmModel {
  const AlarmModel({
    required this.id,
    required this.label,
    required this.hour,
    required this.minute,
    required this.enabled,
    required this.repeatDays,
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

  /// JSON ↔ Hive
  factory AlarmModel.fromJson(Map<String, dynamic> json) => AlarmModel(
        id: json['id'] as String,
        label: json['label'] as String? ?? '',
        hour: json['hour'] as int? ?? 0,
        minute: json['minute'] as int? ?? 0,
        enabled: json['enabled'] as bool? ?? false,
        repeatDays: List<int>.from(json['repeatDays'] as List? ?? []),
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String)
            : null,
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'] as String)
            : null,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'hour': hour,
        'minute': minute,
        'enabled': enabled,
        'repeatDays': repeatDays,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  /// Firestore
  factory AlarmModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return AlarmModel(
      id: doc.id,
      label: data[AppConstants.fieldLabel] as String? ?? '',
      hour: data[AppConstants.fieldHour] as int? ?? 0,
      minute: data[AppConstants.fieldMinute] as int? ?? 0,
      enabled: data[AppConstants.fieldEnabled] as bool? ?? false,
      repeatDays: List<int>.from(data[AppConstants.fieldRepeatDays] as List? ?? []),
      createdAt: (data[AppConstants.fieldCreatedAt] as Timestamp?)?.toDate(),
      updatedAt: (data[AppConstants.fieldUpdatedAt] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        AppConstants.fieldLabel: label,
        AppConstants.fieldHour: hour,
        AppConstants.fieldMinute: minute,
        AppConstants.fieldEnabled: enabled,
        AppConstants.fieldRepeatDays: repeatDays,
        AppConstants.fieldCreatedAt: createdAt != null
            ? Timestamp.fromDate(createdAt!)
            : FieldValue.serverTimestamp(),
        AppConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
      };

  AlarmEntity toEntity() => AlarmEntity(
        id: id,
        label: label,
        hour: hour,
        minute: minute,
        enabled: enabled,
        repeatDays: repeatDays,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory AlarmModel.fromEntity(AlarmEntity entity) => AlarmModel(
        id: entity.id,
        label: entity.label,
        hour: entity.hour,
        minute: entity.minute,
        enabled: entity.enabled,
        repeatDays: entity.repeatDays,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  AlarmModel copyWith({
    String? id,
    String? label,
    int? hour,
    int? minute,
    bool? enabled,
    List<int>? repeatDays,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      AlarmModel(
        id: id ?? this.id,
        label: label ?? this.label,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        enabled: enabled ?? this.enabled,
        repeatDays: repeatDays ?? this.repeatDays,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
