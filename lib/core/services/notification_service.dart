import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_alarm/app/constants/app_constants.dart';
import 'package:smart_alarm/app/constants/app_strings.dart';
import 'package:smart_alarm/core/services/hive_service.dart';
import 'package:smart_alarm/core/utils/firestore_helper.dart';
import 'package:smart_alarm/features/alarms/data/models/alarm_model.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

const _kSnoozeActionId = 'snooze';
const _kDismissActionId = 'dismiss';

/// Wraps [FlutterLocalNotificationsPlugin] with a clean, alarm-oriented API.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    final timezoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timezoneName));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationResponse,
    );

    if (Platform.isAndroid) {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(
            const AndroidNotificationChannel(
              AppConstants.alarmChannelId,
              AppConstants.alarmChannelName,
              description: AppConstants.alarmChannelDesc,
              importance: Importance.max,
              playSound: true,
              sound: UriAndroidNotificationSound('content://settings/system/alarm_alert'),
              audioAttributesUsage: AudioAttributesUsage.alarm,
              enableVibration: true,
              enableLights: true,
            ),
          );
    }

    _initialized = true;
    debugPrint('[NotificationService] Initialized with timezone: $timezoneName');
  }

  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return true;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? false;
  }

  Future<bool> get hasPermission async {
    if (!Platform.isAndroid) return true;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.areNotificationsEnabled();
    return granted ?? false;
  }

  Future<void> scheduleAlarm({
    required int notificationId,
    required String alarmId,
    required String label,
    required int hour,
    required int minute,
    required List<int> repeatDays,
  }) async {
    if (!_initialized) await initialize();

    await cancelAlarm(notificationId);

    final now = tz.TZDateTime.now(tz.local);

    if (repeatDays.isEmpty) {
      var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
      if (scheduledDate.isBefore(now)) {
        scheduledDate = scheduledDate.add(const Duration(days: 1));
      }
      await _schedule(
        notificationId: notificationId,
        alarmId: alarmId,
        label: label,
        scheduledDate: scheduledDate,
        matchDateTimeComponents: null,
      );
    } else {
      for (final day in repeatDays) {
        final dayNotifId = _dayNotifId(notificationId, day);
        final nextDay = _nextDateForWeekday(hour, minute, day, now);
        await _schedule(
          notificationId: dayNotifId,
          alarmId: alarmId,
          label: label,
          scheduledDate: nextDay,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    }
  }

  Future<void> _schedule({
    required int notificationId,
    required String alarmId,
    required String label,
    required tz.TZDateTime scheduledDate,
    required DateTimeComponents? matchDateTimeComponents,
  }) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        AppConstants.alarmChannelId,
        AppConstants.alarmChannelName,
        channelDescription: AppConstants.alarmChannelDesc,
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        fullScreenIntent: true,
        playSound: true,
        sound: const UriAndroidNotificationSound('content://settings/system/alarm_alert'),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        additionalFlags: Int32List.fromList(<int>[4]), // Insistent (loops sound until dismissed)
        enableVibration: true,
        actions: [
          const AndroidNotificationAction(
            _kSnoozeActionId,
            AppStrings.snoozeAction,
            showsUserInterface: false,
          ),
          const AndroidNotificationAction(
            _kDismissActionId,
            AppStrings.dismissAction,
          ),
        ],
      ),
    );

    await _plugin.zonedSchedule(
      notificationId,
      AppStrings.alarmNotifTitle,
      label.isNotEmpty ? label : 'Alarm',
      scheduledDate,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: alarmId,
      matchDateTimeComponents: matchDateTimeComponents,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    debugPrint('[NotificationService] Scheduled #$notificationId at $scheduledDate');
  }

  Future<void> cancelAlarm(int notificationId) async {
    await _plugin.cancel(notificationId);
    for (var day = 1; day <= 7; day++) {
      await _plugin.cancel(_dayNotifId(notificationId, day));
    }
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
    debugPrint('[NotificationService] Cancelled all scheduled notifications.');
  }

  Future<void> scheduleSnooze({required int notificationId, required String label}) async {
    final snoozeTime = tz.TZDateTime.now(tz.local)
        .add(const Duration(minutes: AppConstants.snoozeMinutes));
    await _schedule(
      notificationId: notificationId + 1000,
      alarmId: 'snooze_$notificationId',
      label: '$label (Snoozed)',
      scheduledDate: snoozeTime,
      matchDateTimeComponents: null,
    );
  }

  static tz.TZDateTime _nextDateForWeekday(int hour, int minute, int weekday, tz.TZDateTime from) {
    var candidate = tz.TZDateTime(tz.local, from.year, from.month, from.day, hour, minute);
    while (candidate.weekday != weekday || candidate.isBefore(from)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  static int _dayNotifId(int base, int day) => base * 10 + day;

  Future<void> _handleAlarmDismiss(String alarmId) async {
    try {
      if (!Hive.isBoxOpen(AppConstants.alarmsBox)) {
        await HiveService.init();
      }
      final box = HiveService.alarmsBox;
      final raw = box.get(alarmId);
      if (raw != null) {
        final model = AlarmModel.fromJson(Map<String, dynamic>.from(raw));
        if (model.repeatDays.isEmpty) {
          final updated = model.copyWith(enabled: false, updatedAt: DateTime.now());
          await box.put(alarmId, updated.toJson());
          debugPrint('[NotificationService] One-time alarm $alarmId disabled on dismiss.');
          
          await _syncAlarmStateToRemote(alarmId, updated);
        }
      }
    } catch (e) {
      debugPrint('[NotificationService] Error handling alarm dismiss: $e');
    }
  }

  Future<void> _syncAlarmStateToRemote(String alarmId, AlarmModel model) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
        await firestore
            .collection(AppConstants.usersCollection)
            .doc(userId)
            .collection(AppConstants.alarmsCollection)
            .doc(alarmId)
            .set(model.toFirestore());
        debugPrint('[NotificationService] Synced disabled state to Firestore for $alarmId.');
      }
    } catch (e) {
      debugPrint('[NotificationService] Failed to sync disabled state: $e');
      try {
        final syncBox = HiveService.pendingSyncBox;
        final userId = FirebaseAuth.instance.currentUser?.uid;
        if (userId != null) {
          await syncBox.put('write_$alarmId', {
            'type': 'write',
            'userId': userId,
            'data': model.toJson(),
          });
        }
      } catch (_) {}
    }
  }
}

void _onNotificationResponse(NotificationResponse response) {
  debugPrint('[NotificationService] Response: ${response.actionId} — ${response.payload}');
  if (response.actionId == _kDismissActionId && response.payload != null) {
    NotificationService.instance._handleAlarmDismiss(response.payload!);
  }
}

@pragma('vm:entry-point')
void _onBackgroundNotificationResponse(NotificationResponse response) {
  debugPrint('[NotificationService] BG Response: ${response.actionId} — ${response.payload}');
  if (response.actionId == 'dismiss' && response.payload != null) {
    NotificationService.instance._handleAlarmDismiss(response.payload!);
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService.instance;
});
