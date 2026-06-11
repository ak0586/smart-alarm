import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_alarm/app/constants/app_strings.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_text_styles.dart';

/// Branded splash shown while Firebase determines auth state.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
             ClipRRect(
               borderRadius: BorderRadius.circular(24),
               child: Image.asset(
                 'assets/images/app_logo.png',
                 width: 90,
                 height: 90,
                 fit: BoxFit.cover,
               ),
             )
                .animate()
                .scale(
                  begin: const Offset(0.4, 0.4),
                  duration: 700.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 400.ms),
            const SizedBox(height: 28),
            Text(
              AppStrings.appName,
              style: AppTextStyles.displaySmall.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            )
                .animate()
                .fadeIn(duration: 500.ms, delay: 300.ms)
                .slideY(begin: 0.2, duration: 500.ms, delay: 300.ms, curve: Curves.easeOut),
            const SizedBox(height: 8),
            Text(
              AppStrings.appTagline,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            )
                .animate()
                .fadeIn(duration: 500.ms, delay: 450.ms),
            const SizedBox(height: 60),
            // Loading indicator
            SizedBox(
              width: 32,
              height: 32,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation(AppColors.primary.withValues(alpha: 0.7)),
              ),
            ).animate().fadeIn(duration: 500.ms, delay: 700.ms),
          ],
        ),
      ),
    );
  }
}
