import 'package:flutter/material.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_spacing.dart';
import 'package:smart_alarm/app/theme/app_text_styles.dart';

/// Stats row showing active/total alarm counts on home screen.
class AlarmStatsRow extends StatelessWidget {
  const AlarmStatsRow({
    super.key,
    required this.total,
    required this.active,
  });

  final int total;
  final int active;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Expanded(child: _StatCard(
          value: active.toString(),
          label: 'Active',
          icon: Icons.notifications_active_rounded,
          color: AppColors.alarmActive,
          isDark: isDark,
        )),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _StatCard(
          value: total.toString(),
          label: 'Total',
          icon: Icons.alarm_rounded,
          color: AppColors.primary,
          isDark: isDark,
        )),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: _StatCard(
          value: (total - active).toString(),
          label: 'Inactive',
          icon: Icons.alarm_off_rounded,
          color: AppColors.alarmInactive,
          isDark: isDark,
        )),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    required this.isDark,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md, horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: AppSpacing.xs),
          Text(
            value,
            style: AppTextStyles.headlineMedium.copyWith(color: color),
          ),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
