import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_alarm/features/alarms/presentation/screens/alarm_form_screen.dart';
import 'package:smart_alarm/features/alarms/presentation/screens/home_screen.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_provider.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_state.dart';
import 'package:smart_alarm/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:smart_alarm/features/auth/presentation/screens/login_screen.dart';
import 'package:smart_alarm/features/auth/presentation/screens/register_screen.dart';
import 'package:smart_alarm/features/auth/presentation/screens/splash_screen.dart';
import 'package:smart_alarm/features/settings/presentation/screens/settings_screen.dart';

class RouterRefreshListenable extends ChangeNotifier {
  void refresh() => notifyListeners();
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final refreshListenable = RouterRefreshListenable();
  ref.listen<AuthState>(
    authNotifierProvider,
    (_, __) {
      refreshListenable.refresh();
    },
  );

  return GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: true,
    refreshListenable: refreshListenable,
    redirect: (context, state) {
      final authState = ref.read(authNotifierProvider);
      final isInitialOrLoading =
          authState is AuthInitial || authState is AuthLoading;
      final isAuthenticated = authState is AuthAuthenticated;
      final isOnAuthPage = state.matchedLocation.startsWith('/auth');
      final isSplash = state.matchedLocation == '/';

      if (isSplash) {
        if (isInitialOrLoading) return null;
        if (isAuthenticated) return '/home';
        return '/auth/login';
      }

      if (!isAuthenticated && !isOnAuthPage && !isSplash) {
        return '/auth/login';
      }
      if (isAuthenticated && isOnAuthPage) return '/home';

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/auth/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/auth/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/auth/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/alarms/add', builder: (_, __) => const AddAlarmScreen()),
      GoRoute(
        path: '/alarms/:id/edit',
        builder: (_, state) => EditAlarmScreen(alarmId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    ],
  );
});

