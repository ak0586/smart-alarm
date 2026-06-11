import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_alarm/app/constants/app_strings.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_spacing.dart';
import 'package:smart_alarm/app/theme/app_text_styles.dart';
import 'package:smart_alarm/core/utils/alarm_time_utils.dart';
import 'package:smart_alarm/core/widgets/app_overlays.dart';
import 'package:smart_alarm/features/alarms/presentation/providers/alarm_provider.dart';
import 'package:smart_alarm/features/alarms/presentation/widgets/alarm_card.dart';
import 'package:smart_alarm/features/alarms/presentation/widgets/alarm_stats_row.dart';
import 'package:smart_alarm/features/alarms/presentation/widgets/next_alarm_banner.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_provider.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final alarmsAsync = ref.watch(alarmListStreamProvider);
    final authUser = ref.watch(authStateStreamProvider).value;

    // Activate sync watcher
    ref.watch(connectivitySyncWatcherProvider);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _HomeAppBar(
            displayName: authUser?.displayName ?? authUser?.email.split('@').first ?? 'there',
            isDark: isDark,
            onSettingsTap: () => context.push('/settings'),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: alarmsAsync.when(
                data: (alarms) {
                  final enabled = alarms.where((a) => a.enabled).toList();
                  final nextAlarm = AlarmTimeUtils.findNextExecutingAlarm(alarms);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: AppSpacing.sm),
                      // Next alarm banner
                      nextAlarm != null
                          ? NextAlarmBanner(alarm: nextAlarm)
                          : const NoNextAlarmCard(),
                      const SizedBox(height: AppSpacing.lg),
                      // Stats
                      AlarmStatsRow(
                        total: alarms.length,
                        active: enabled.length,
                      ).animate().fadeIn(duration: 400.ms, delay: 200.ms),
                      const SizedBox(height: AppSpacing.lg),
                      // Section header
                      _SectionHeader(isDark: isDark),
                      const SizedBox(height: AppSpacing.md),
                      // Alarm list
                      if (alarms.isEmpty)
                        _EmptyAlarmList(isDark: isDark)
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: alarms.length,
                          itemBuilder: (ctx, i) {
                            final alarm = alarms[i];
                            return AlarmCard(
                              key: ValueKey(alarm.id),
                              alarm: alarm,
                              index: i,
                              onTap: () => context.push('/alarms/${alarm.id}/edit'),
                              onToggle: (v) => ref
                                  .read(alarmCrudNotifierProvider.notifier)
                                  .toggle(alarm.id, enabled: v),
                              onDelete: () async {
                                final confirmed = await showConfirmationDialog(
                                  context,
                                  title: AppStrings.deleteAlarmTitle,
                                  body: AppStrings.deleteAlarmBody,
                                  confirmLabel: AppStrings.deleteAlarm,
                                  isDestructive: true,
                                );
                                if (confirmed && context.mounted) {
                                  await ref
                                      .read(alarmCrudNotifierProvider.notifier)
                                      .delete(alarm.id);
                                  if (context.mounted) {
                                    showSuccessSnackBar(context, AppStrings.alarmDeleted);
                                  }
                                  return true;
                                }
                                return false;
                              },
                            );
                          },
                        ),
                      const SizedBox(height: 100), // FAB clearance
                    ],
                  );
                },
                loading: () => const _AlarmListSkeleton(),
                error: (e, _) => _ErrorState(message: e.toString()),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/alarms/add'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Alarm'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      )
          .animate()
          .scale(begin: const Offset(0, 0), duration: 400.ms, delay: 500.ms, curve: Curves.elasticOut),
    );
  }
}

class _HomeAppBar extends StatelessWidget {
  const _HomeAppBar({
    required this.displayName,
    required this.isDark,
    required this.onSettingsTap,
  });

  final String displayName;
  final bool isDark;
  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      floating: true,
      expandedHeight: 100,
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      flexibleSpace: FlexibleSpaceBar(
        titlePadding: const EdgeInsets.only(left: AppSpacing.md, bottom: AppSpacing.md),
        title: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${AlarmTimeUtils.greeting()},',
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                fontSize: 12,
              ),
            ),
            Text(
              '$displayName 👋',
              style: AppTextStyles.headlineSmall.copyWith(
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurfaceVariant : AppColors.lightSurfaceVariant,
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Icon(
              Icons.settings_rounded,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              size: 20,
            ),
          ),
          onPressed: onSettingsTap,
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Your Alarms',
          style: AppTextStyles.headlineSmall.copyWith(
            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms, delay: 300.ms);
  }
}

class _EmptyAlarmList extends StatelessWidget {
  const _EmptyAlarmList({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
        child: Column(
          children: [
            Icon(
              Icons.alarm_add_rounded,
              size: 72,
              color: isDark ? AppColors.darkTextDisabled : AppColors.lightTextDisabled,
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.1, 1.1), duration: 2000.ms),
            const SizedBox(height: AppSpacing.md),
            Text(AppStrings.noAlarmsSet, style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              AppStrings.noAlarmsSubtitle,
              style: AppTextStyles.bodySmall.copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 300.ms);
  }
}

class _AlarmListSkeleton extends StatelessWidget {
  const _AlarmListSkeleton();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      children: List.generate(
        3,
        (i) => Container(
          height: 96,
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCard : AppColors.lightCard,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          ),
        )
            .animate(delay: Duration(milliseconds: 100 * i))
            .shimmer(duration: 1200.ms, color: AppColors.primary.withValues(alpha: 0.04)),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
            const SizedBox(height: AppSpacing.md),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
