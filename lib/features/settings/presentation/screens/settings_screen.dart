import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:smart_alarm/app/constants/app_strings.dart';
import 'package:smart_alarm/app/theme/app_colors.dart';
import 'package:smart_alarm/app/theme/app_spacing.dart';
import 'package:smart_alarm/app/theme/app_text_styles.dart';
import 'package:smart_alarm/core/services/notification_service.dart';
import 'package:smart_alarm/core/widgets/app_overlays.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_provider.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_state.dart';
import 'package:smart_alarm/features/settings/presentation/providers/settings_provider.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = ref.watch(settingsNotifierProvider);
    final authUser = ref.watch(authStateStreamProvider).value;
    final authState = ref.watch(authNotifierProvider);
    final isAuthLoading = authState is AuthLoading;

    ref.listen<AuthState>(authNotifierProvider, (_, state) {
      if (state is AuthError) {
        showErrorSnackBar(context, state.message);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              // Account card
              _AccountCard(
                email: authUser?.email ?? '',
                isDark: isDark,
              ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05),
              const SizedBox(height: AppSpacing.lg),

              // Appearance section
              _SectionLabel(label: AppStrings.appearance, isDark: isDark),
              _SettingsTile(
                icon: isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                iconColor: AppColors.primary,
                title: AppStrings.darkMode,
                subtitle: AppStrings.darkModeSubtitle,
                isDark: isDark,
                trailing: Switch(
                  value: settings.isDarkMode,
                  onChanged: (v) =>
                      ref.read(settingsNotifierProvider.notifier).setDarkMode(v),
                ),
              ).animate(delay: 100.ms).fadeIn(duration: 400.ms),
              const SizedBox(height: AppSpacing.md),

              // Notifications section
              _SectionLabel(label: AppStrings.notifications, isDark: isDark),
              _NotificationPermissionTile(isDark: isDark)
                  .animate(delay: 150.ms)
                  .fadeIn(duration: 400.ms),
              const SizedBox(height: AppSpacing.md),

              // Account section
              _SectionLabel(label: AppStrings.account, isDark: isDark),
              _SettingsTile(
                icon: Icons.logout_rounded,
                iconColor: AppColors.error,
                title: AppStrings.logout,
                isDark: isDark,
                onTap: () async {
                  final confirmed = await showConfirmationDialog(
                    context,
                    title: AppStrings.logoutConfirmTitle,
                    body: AppStrings.logoutConfirmBody,
                    confirmLabel: AppStrings.logout,
                    isDestructive: true,
                  );
                  if (confirmed && context.mounted) {
                    await ref.read(authNotifierProvider.notifier).logout();
                  }
                },
              ).animate(delay: 200.ms).fadeIn(duration: 400.ms),
              const SizedBox(height: AppSpacing.md),

              _SettingsTile(
                icon: Icons.delete_forever_rounded,
                iconColor: AppColors.error,
                title: AppStrings.deleteAccount,
                subtitle: AppStrings.deleteAccountSubtitle,
                isDark: isDark,
                onTap: () async {
                  final confirmed = await showConfirmationDialog(
                    context,
                    title: AppStrings.deleteAccountConfirmTitle,
                    body: AppStrings.deleteAccountConfirmBody,
                    confirmLabel: 'Delete',
                    isDestructive: true,
                  );
                  if (confirmed && context.mounted) {
                    try {
                      final messenger = ScaffoldMessenger.of(context);
                      await ref.read(authNotifierProvider.notifier).deleteAccount();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Row(
                            children: [
                              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  'Account successfully deleted',
                                  style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                          backgroundColor: AppColors.success,
                          behavior: SnackBarBehavior.floating,
                          margin: const EdgeInsets.all(AppSpacing.md),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                        ),
                      );
                    } catch (e) {
                      if (context.mounted) {
                        showErrorSnackBar(context, e.toString());
                      }
                    }
                  }
                },
              ).animate(delay: 250.ms).fadeIn(duration: 400.ms),
              const SizedBox(height: AppSpacing.xl),

              // Version
              _VersionTile(isDark: isDark)
                  .animate(delay: 300.ms)
                  .fadeIn(duration: 400.ms),
            ],
          ),
          if (isAuthLoading)
            const LoadingOverlay(message: 'Processing...')
                .animate()
                .fadeIn(duration: 200.ms),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.email, required this.isDark});

  final String email;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColors.gradientPrimary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: Colors.white.withValues(alpha: 0.2),
            child: Text(
              email.isNotEmpty ? email[0].toUpperCase() : 'U',
              style: AppTextStyles.headlineSmall.copyWith(color: Colors.white),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Signed in as',
                  style: AppTextStyles.labelSmall.copyWith(color: Colors.white70),
                ),
                Text(
                  email,
                  style: AppTextStyles.titleSmall.copyWith(color: Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const Icon(Icons.verified_rounded, color: Colors.white70, size: 20),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label, required this.isDark});

  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
      child: Text(
        label.toUpperCase(),
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.primary,
          letterSpacing: 1.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.isDark,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCard : AppColors.lightCard,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.titleSmall),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) trailing!,
            if (trailing == null && onTap != null)
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
          ],
        ),
      ),
    );
  }
}

class _NotificationPermissionTile extends ConsumerWidget {
  const _NotificationPermissionTile({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<bool>(
      future: NotificationService.instance.hasPermission,
      builder: (ctx, snap) {
        final hasPermission = snap.data ?? false;
        return _SettingsTile(
          icon: hasPermission
              ? Icons.notifications_active_rounded
              : Icons.notifications_off_rounded,
          iconColor: hasPermission ? AppColors.success : AppColors.warning,
          title: AppStrings.notificationPermission,
          subtitle: hasPermission ? AppStrings.permissionGranted : AppStrings.permissionDenied,
          isDark: isDark,
          onTap: hasPermission
              ? null
              : () async {
                  await NotificationService.instance.requestPermission();
                  // Trigger rebuild
                  (ctx as Element).markNeedsBuild();
                },
        );
      },
    );
  }
}

class _VersionTile extends StatelessWidget {
  const _VersionTile({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (ctx, snap) {
        final version = snap.data?.version ?? '1.0.0';
        final build = snap.data?.buildNumber ?? '1';
        return Center(
          child: Text(
            '${AppStrings.appName} v$version ($build)',
            style: AppTextStyles.labelSmall.copyWith(
              color: isDark ? AppColors.darkTextDisabled : AppColors.lightTextDisabled,
            ),
          ),
        );
      },
    );
  }
}
