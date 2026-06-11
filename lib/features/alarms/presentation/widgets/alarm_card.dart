import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_alarm/app/constants/app_constants.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_spacing.dart';
import 'package:smart_alarm/app/theme/app_text_styles.dart';
import 'package:smart_alarm/core/utils/alarm_time_utils.dart';
import 'package:smart_alarm/features/alarms/domain/entities/alarm_entity.dart';

/// Polished alarm list card with glassmorphism styling, toggle, and swipe-to-delete.
class AlarmCard extends StatelessWidget {
  const AlarmCard({
    super.key,
    required this.alarm,
    required this.onToggle,
    required this.onTap,
    required this.onDelete,
    required this.index,
  });

  final AlarmEntity alarm;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final Future<bool?> Function() onDelete;
  final int index;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isEnabled = alarm.enabled;
    final timeText = AlarmTimeUtils.formatTime(alarm.hour, alarm.minute);
    final repeatText = AlarmTimeUtils.formatRepeatDays(alarm.repeatDays);

    return Dismissible(
      key: ValueKey(alarm.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => onDelete(),
      background: _DismissBackground(),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: AppConstants.animNormal,
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          decoration: BoxDecoration(
            gradient: isEnabled && isDark
                ? LinearGradient(
                    colors: [
                      AppColors.primary.withValues(alpha: 0.12),
                      AppColors.darkCard,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isEnabled && !isDark
                ? AppColors.primary.withValues(alpha: 0.04)
                : isDark
                    ? AppColors.darkCard
                    : AppColors.lightCard,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            border: Border.all(
              color: isEnabled
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : isDark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder,
              width: isEnabled ? 1.5 : 1,
            ),
            boxShadow: isEnabled
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.04),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Time
                      AnimatedDefaultTextStyle(
                        duration: AppConstants.animFast,
                        style: AppTextStyles.timeCompact.copyWith(
                          color: isEnabled
                              ? isDark
                                  ? AppColors.darkTextPrimary
                                  : AppColors.lightTextPrimary
                              : isDark
                                  ? AppColors.darkTextDisabled
                                  : AppColors.lightTextDisabled,
                        ),
                        child: Text(timeText),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      // Label
                      Text(
                        alarm.label.isNotEmpty ? alarm.label : 'Alarm',
                        style: AppTextStyles.titleSmall.copyWith(
                          color: isEnabled
                              ? isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary
                              : isDark
                                  ? AppColors.darkTextDisabled
                                  : AppColors.lightTextDisabled,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      // Repeat chip
                      _RepeatChip(
                        text: repeatText,
                        isEnabled: isEnabled,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                // Toggle
                Switch(
                  value: isEnabled,
                  onChanged: onToggle,
                ),
              ],
            ),
          ),
        )
            .animate(delay: Duration(milliseconds: 80 * index))
            .fadeIn(duration: 400.ms)
            .slideX(begin: 0.08, duration: 400.ms, curve: Curves.easeOut),
      ),
    );
  }
}

class _RepeatChip extends StatelessWidget {
  const _RepeatChip({
    required this.text,
    required this.isEnabled,
    required this.isDark,
  });

  final String text;
  final bool isEnabled;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isEnabled
            ? AppColors.primary.withValues(alpha: 0.12)
            : isDark
                ? AppColors.darkSurfaceVariant
                : AppColors.lightSurfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusRound),
      ),
      child: Text(
        text,
        style: AppTextStyles.labelSmall.copyWith(
          color: isEnabled
              ? AppColors.primary
              : isDark
                  ? AppColors.darkTextDisabled
                  : AppColors.lightTextDisabled,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DismissBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppSpacing.lg),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.delete_rounded, color: AppColors.error, size: 28),
          SizedBox(height: 4),
          Text(
            'Delete',
            style: TextStyle(
              color: AppColors.error,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}


