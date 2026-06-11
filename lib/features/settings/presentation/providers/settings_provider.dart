import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_alarm/core/services/hive_service.dart';
import 'package:smart_alarm/features/settings/domain/entities/user_preferences.dart';

const _kDarkModeKey = 'dark_mode';
const _kNotificationsKey = 'notifications_enabled';

final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, UserPreferences>((ref) {
  return SettingsNotifier();
});

class SettingsNotifier extends StateNotifier<UserPreferences> {
  SettingsNotifier() : super(_loadFromHive());

  static UserPreferences _loadFromHive() {
    final box = HiveService.settingsBox;
    return UserPreferences(
      isDarkMode: box.get(_kDarkModeKey, defaultValue: true) as bool,
      notificationsEnabled: box.get(_kNotificationsKey, defaultValue: true) as bool,
    );
  }

  Future<void> setDarkMode(bool value) async {
    await HiveService.settingsBox.put(_kDarkModeKey, value);
    state = state.copyWith(isDarkMode: value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    await HiveService.settingsBox.put(_kNotificationsKey, value);
    state = state.copyWith(notificationsEnabled: value);
  }
}
