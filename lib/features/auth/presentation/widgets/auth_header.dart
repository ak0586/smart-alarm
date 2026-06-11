import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_spacing.dart';
import 'package:smart_alarm/app/theme/app_text_styles.dart';

/// Reusable header for all auth screens: logo + headline + subtitle.
class AuthHeader extends StatelessWidget {
  const AuthHeader({
    super.key,
    required this.headline,
    required this.subtitle,
    this.showLogo = true,
  });

  final String headline;
  final String subtitle;
  final bool showLogo;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (showLogo) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: Image.asset(
                'assets/images/app_logo.png',
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            )
                .animate()
                .scale(
                  begin: const Offset(0.6, 0.6),
                  duration: 500.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 300.ms),
            const SizedBox(height: AppSpacing.lg),
          ],
          Text(
            headline,
            textAlign: TextAlign.center,
            style: AppTextStyles.headlineLarge.copyWith(
              color: isDark
                  ? AppColors.darkTextPrimary
                  : AppColors.lightTextPrimary,
            ),
          )
              .animate()
              .slideY(begin: 0.15, duration: 400.ms, curve: Curves.easeOut)
              .fadeIn(duration: 400.ms),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          )
              .animate()
              .slideY(
                  begin: 0.15,
                  duration: 400.ms,
                  delay: 60.ms,
                  curve: Curves.easeOut)
              .fadeIn(duration: 400.ms, delay: 60.ms),
        ],
      ),
    );
  }
}
