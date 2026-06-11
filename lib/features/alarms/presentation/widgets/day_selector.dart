import 'package:flutter/material.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_spacing.dart';
import 'package:smart_alarm/app/theme/app_text_styles.dart';
import 'package:smart_alarm/core/utils/alarm_time_utils.dart';

/// Weekday selector used in Add/Edit alarm screens.
/// Uses ISO weekday numbers: 1=Mon, 7=Sun.
class DaySelector extends StatelessWidget {
  const DaySelector({
    super.key,
    required this.selectedDays,
    required this.onChanged,
  });

  final List<int> selectedDays;
  final ValueChanged<List<int>> onChanged;

  static const _days = [
    (1, 'M'),
    (2, 'T'),
    (3, 'W'),
    (4, 'T'),
    (5, 'F'),
    (6, 'S'),
    (7, 'S'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Repeat',
          style: AppTextStyles.labelLarge.copyWith(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: _days.map((day) {
            final isSelected = selectedDays.contains(day.$1);
            return _DayChip(
              label: day.$2,
              isSelected: isSelected,
              isDark: isDark,
              onTap: () {
                final next = List<int>.from(selectedDays);
                if (isSelected) {
                  next.remove(day.$1);
                } else {
                  next.add(day.$1);
                  next.sort();
                }
                onChanged(next);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          AlarmTimeUtils.formatRepeatDays(selectedDays),
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isSelected ? AppColors.gradientPrimary : null,
          color: isSelected
              ? null
              : isDark
                  ? AppColors.darkSurfaceVariant
                  : AppColors.lightSurfaceVariant,
          border: Border.all(
            color: isSelected
                ? AppColors.primary
                : isDark
                    ? AppColors.darkBorder
                    : AppColors.lightBorder,
            width: isSelected ? 0 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: Text(
            label,
            style: AppTextStyles.labelMedium.copyWith(
              color: isSelected
                  ? Colors.white
                  : isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
