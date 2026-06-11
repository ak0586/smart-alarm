import 'package:intl/intl.dart';
import 'package:smart_alarm/app/constants/app_strings.dart';
import 'package:smart_alarm/features/alarms/domain/entities/alarm_entity.dart';

abstract final class AlarmTimeUtils {
  /// Returns a formatted time string like "7:30 AM"
  static String formatTime(int hour, int minute) {
    final now = DateTime.now();
    final dt = DateTime(now.year, now.month, now.day, hour, minute);
    return DateFormat('h:mm a').format(dt);
  }

  /// Returns a human-readable "in X minutes/hours" string for next alarm.
  static String timeUntilAlarm(int hour, int minute, List<int> repeatDays) {
    final now = DateTime.now();
    final next = nextAlarmDateTime(hour, minute, repeatDays, now);
    if (next == null) return '';

    final diff = next.difference(now);
    if (diff.inMinutes < 60) {
      return '${AppStrings.alarmRings} ${diff.inMinutes} min';
    } else if (diff.inHours < 24) {
      final h = diff.inHours;
      final m = diff.inMinutes % 60;
      return m > 0
          ? '${AppStrings.alarmRings} ${h}h ${m}m'
          : '${AppStrings.alarmRings} ${h}h';
    }
    return '${AppStrings.alarmRings} ${diff.inDays}d';
  }

  /// Returns the next [DateTime] this alarm will fire, or null if disabled.
  static DateTime? nextAlarmDateTime(
    int hour,
    int minute,
    List<int> repeatDays,
    DateTime from,
  ) {
    var candidate = DateTime(from.year, from.month, from.day, hour, minute);
    if (repeatDays.isEmpty) {
      if (candidate.isAfter(from)) return candidate;
      return candidate.add(const Duration(days: 1));
    }

    for (var offset = 0; offset < 8; offset++) {
      final day = candidate.add(Duration(days: offset));
      if (repeatDays.contains(day.weekday) &&
          day.isAfter(from.subtract(const Duration(minutes: 1)))) {
        final result = DateTime(day.year, day.month, day.day, hour, minute);
        if (result.isAfter(from)) return result;
      }
    }
    return null;
  }

  /// Finds and returns the chronologically next executing alarm from current time.
  static AlarmEntity? findNextExecutingAlarm(List<AlarmEntity> alarms) {
    if (alarms.isEmpty) return null;

    final now = DateTime.now();
    AlarmEntity? nextAlarm;
    DateTime? minDateTime;

    for (final alarm in alarms) {
      if (!alarm.enabled) continue;
      final nextTime = nextAlarmDateTime(alarm.hour, alarm.minute, alarm.repeatDays, now);
      if (nextTime != null) {
        if (minDateTime == null || nextTime.isBefore(minDateTime)) {
          minDateTime = nextTime;
          nextAlarm = alarm;
        }
      }
    }
    return nextAlarm;
  }

  /// Stable integer notification ID from alarm UUID (uses hashCode modulo).
  static int notifId(String alarmId) => alarmId.hashCode.abs() % 100000;

  /// Formats repeat days to a short string e.g. "Mon, Wed, Fri"
  static String formatRepeatDays(List<int> days) {
    if (days.isEmpty) return AppStrings.noRepeat;
    if (days.length == 7) return 'Every day';
    if (days.toSet().containsAll({6, 7}) && days.length == 2) return 'Weekends';
    if (days.toSet().containsAll({1, 2, 3, 4, 5}) && days.length == 5) {
      return 'Weekdays';
    }
    const names = {
      1: AppStrings.monday,
      2: AppStrings.tuesday,
      3: AppStrings.wednesday,
      4: AppStrings.thursday,
      5: AppStrings.friday,
      6: AppStrings.saturday,
      7: AppStrings.sunday,
    };
    final sorted = List<int>.from(days)..sort();
    return sorted.map((d) => names[d] ?? '').join(', ');
  }

  /// Greeting based on current hour
  static String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return AppStrings.greetingMorning;
    if (hour < 17) return AppStrings.greetingAfternoon;
    if (hour < 21) return AppStrings.greetingEvening;
    return AppStrings.greetingNight;
  }
}
