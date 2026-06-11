// Core color palette for Smart Alarm.
// Primary: indigo-violet — conveys calm focus, perfect for a sleep/alarm context.
import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand
  static const primary = Color(0xFF6C63FF);
  static const primaryVariant = Color(0xFF4E46E5);
  static const secondary = Color(0xFFFF6584);
  static const secondaryVariant = Color(0xFFE04F6B);
  static const tertiary = Color(0xFF43E6B5);

  // Surfaces — dark
  static const darkBackground = Color(0xFF0D0C1D);
  static const darkSurface = Color(0xFF13122A);
  static const darkSurfaceVariant = Color(0xFF1E1C38);
  static const darkCard = Color(0xFF1A1930);
  static const darkBorder = Color(0xFF2E2C4E);

  // Surfaces — light
  static const lightBackground = Color(0xFFF5F4FF);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceVariant = Color(0xFFEEECFF);
  static const lightCard = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE0DEFF);

  // Text — dark
  static const darkTextPrimary = Color(0xFFF0EEFF);
  static const darkTextSecondary = Color(0xFF9D9BB8);
  static const darkTextDisabled = Color(0xFF5A586F);

  // Text — light
  static const lightTextPrimary = Color(0xFF1A1833);
  static const lightTextSecondary = Color(0xFF6B6885);
  static const lightTextDisabled = Color(0xFFBDBBD4);

  // Status
  static const error = Color(0xFFFF5F6D);
  static const success = Color(0xFF43E6B5);
  static const warning = Color(0xFFFFB547);
  static const info = Color(0xFF6C63FF);

  // Alarm states
  static const alarmActive = Color(0xFF43E6B5);
  static const alarmInactive = Color(0xFF5A586F);
  static const alarmSoon = Color(0xFFFFB547);

  // Gradient presets
  static const gradientPrimary = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF4E46E5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientSecondary = LinearGradient(
    colors: [Color(0xFFFF6584), Color(0xFFE04F6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const gradientCard = LinearGradient(
    colors: [Color(0xFF1E1C38), Color(0xFF13122A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
