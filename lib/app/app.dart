import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_alarm/app/router/app_router.dart';
import 'package:smart_alarm/app/theme/app_theme.dart';
import 'package:smart_alarm/core/services/fcm_service.dart';
import 'package:smart_alarm/features/settings/presentation/providers/settings_provider.dart';

/// Root application widget. Consumes theme and router from Riverpod.
class SmartAlarmApp extends ConsumerStatefulWidget {
  const SmartAlarmApp({super.key});

  @override
  ConsumerState<SmartAlarmApp> createState() => _SmartAlarmAppState();
}

class _SmartAlarmAppState extends ConsumerState<SmartAlarmApp> {
  @override
  void initState() {
    super.initState();
    // Initialize FCM service to manage token updates
    ref.read(fcmServiceProvider).initialize();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final settings = ref.watch(settingsNotifierProvider);

    return MaterialApp.router(
      title: 'Smart Alarm',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      routerConfig: router,
    );
  }
}
