import 'package:equatable/equatable.dart';

class UserPreferences extends Equatable {
  const UserPreferences({
    this.isDarkMode = true,
    this.notificationsEnabled = true,
  });

  final bool isDarkMode;
  final bool notificationsEnabled;

  static const defaults = UserPreferences();

  UserPreferences copyWith({
    bool? isDarkMode,
    bool? notificationsEnabled,
  }) =>
      UserPreferences(
        isDarkMode: isDarkMode ?? this.isDarkMode,
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      );

  @override
  List<Object?> get props => [isDarkMode, notificationsEnabled];
}
