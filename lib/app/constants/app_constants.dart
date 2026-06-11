abstract final class AppConstants {
  // Hive box names
  static const String alarmsBox = 'alarms_box';
  static const String pendingSyncBox = 'pending_sync_box';
  static const String settingsBox = 'settings_box';

  // Hive type IDs
  static const int alarmModelTypeId = 0;
  static const int pendingSyncItemTypeId = 1;

  // Firestore collections
  static const String usersCollection = 'users';
  static const String alarmsCollection = 'alarms';
  static const String settingsCollection = 'settings';

  // Firestore field names
  static const String fieldLabel = 'label';
  static const String fieldHour = 'hour';
  static const String fieldMinute = 'minute';
  static const String fieldEnabled = 'enabled';
  static const String fieldRepeatDays = 'repeatDays';
  static const String fieldCreatedAt = 'createdAt';
  static const String fieldUpdatedAt = 'updatedAt';

  // Notification channels
  static const String alarmChannelId = 'smart_alarm_channel_v2';
  static const String alarmChannelName = 'Alarm Notifications';
  static const String alarmChannelDesc = 'Smart Alarm scheduled alarm notifications';
  static const int snoozeMinutes = 5;
  static const int snoozeActionId = 0;

  // Local notification payload keys
  static const String notifPayloadAlarmId = 'alarm_id';

  // Animation durations
  static const Duration animFast = Duration(milliseconds: 200);
  static const Duration animNormal = Duration(milliseconds: 350);
  static const Duration animSlow = Duration(milliseconds: 500);
  static const Duration splashDuration = Duration(milliseconds: 2000);

  // Misc
  static const int maxAlarmLabel = 50;
  static const Duration syncDebounce = Duration(seconds: 2);
}
