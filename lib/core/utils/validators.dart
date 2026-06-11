import 'package:smart_alarm/app/constants/app_strings.dart';

abstract final class Validators {
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.emailRequired;
    final emailRegex = RegExp(r'^[\w.+\-]+@[\w\-]+\.[a-z]{2,}$', caseSensitive: false);
    if (!emailRegex.hasMatch(value.trim())) return AppStrings.emailInvalid;
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return AppStrings.passwordRequired;
    if (value.length < 8) return AppStrings.passwordTooShort;
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    final base = password(value);
    if (base != null) return base;
    if (value != original) return AppStrings.passwordsMismatch;
    return null;
  }

  static String? alarmLabel(String? value) {
    if (value == null || value.trim().isEmpty) return AppStrings.labelRequired;
    if (value.trim().length > 50) return AppStrings.labelTooLong;
    return null;
  }
}
