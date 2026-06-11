import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_alarm/core/utils/firestore_helper.dart';
import 'package:smart_alarm/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:smart_alarm/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:smart_alarm/features/auth/domain/entities/user_entity.dart';
import 'package:smart_alarm/features/auth/domain/repositories/auth_repository.dart';
import 'package:smart_alarm/features/auth/domain/usecases/auth_usecases.dart';
import 'package:smart_alarm/core/services/fcm_service.dart';
import 'package:smart_alarm/core/services/hive_service.dart';
import 'package:smart_alarm/core/services/notification_service.dart';
import 'package:smart_alarm/core/services/connectivity_service.dart';
import 'package:smart_alarm/features/alarms/presentation/providers/alarm_provider.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_state.dart';

// ── Dependency wiring ─────────────────────────────────────────────────────────

final firebaseAuthDataSourceProvider = Provider<FirebaseAuthDataSource>((ref) {
  return FirebaseAuthDataSource(FirebaseAuth.instance);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(firebaseAuthDataSourceProvider));
});

// ── Use case providers ────────────────────────────────────────────────────────

final loginUseCaseProvider = Provider<LoginUseCase>((ref) {
  return LoginUseCase(ref.watch(authRepositoryProvider));
});

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) {
  return RegisterUseCase(ref.watch(authRepositoryProvider));
});

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) {
  return LogoutUseCase(ref.watch(authRepositoryProvider));
});

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) {
  return ResetPasswordUseCase(ref.watch(authRepositoryProvider));
});

final signInWithGoogleUseCaseProvider = Provider<SignInWithGoogleUseCase>((ref) {
  return SignInWithGoogleUseCase(ref.watch(authRepositoryProvider));
});

final deleteAccountUseCaseProvider = Provider<DeleteAccountUseCase>((ref) {
  return DeleteAccountUseCase(ref.watch(authRepositoryProvider));
});

/// Streams the currently authenticated user (or null).
final authStateStreamProvider = StreamProvider<UserEntity?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

// ── Auth notifier ─────────────────────────────────────────────────────────────

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref);
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._ref)
      : super(
          _ref.read(authRepositoryProvider).currentUser != null
              ? AuthAuthenticated(_ref.read(authRepositoryProvider).currentUser!)
              : const AuthUnauthenticated(),
        ) {
    // Listen to auth stream and update state automatically
    _ref.listen<AsyncValue<UserEntity?>>(
      authStateStreamProvider,
      (_, next) {
        next.when(
          data: (user) {
            if (user != null) {
              state = AuthAuthenticated(user);
              _syncUserDocument(user);
            } else {
              state = const AuthUnauthenticated();
            }
          },
          loading: () {}, // Do not overwrite synchronous initial state with loading
          error: (e, _) => state = const AuthUnauthenticated(),
        );
      },
      fireImmediately: true,
    );
  }

  final Ref _ref;

  Future<void> login({required String email, required String password}) async {
    state = const AuthLoading();
    try {
      await _ref.read(loginUseCaseProvider).call(email: email, password: password);
      // State updated via auth stream listener
    } catch (e) {
      state = AuthError(e.toString());
      rethrow;
    }
  }

  Future<void> register({required String email, required String password}) async {
    state = const AuthLoading();
    try {
      await _ref.read(registerUseCaseProvider).call(email: email, password: password);
    } catch (e) {
      state = AuthError(e.toString());
      rethrow;
    }
  }

  Future<void> resetPassword(String email) async {
    state = const AuthLoading();
    try {
      await _ref.read(resetPasswordUseCaseProvider).call(email);
      state = const AuthUnauthenticated();
    } catch (e) {
      state = AuthError(e.toString());
      rethrow;
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AuthLoading();
    try {
      await _ref.read(signInWithGoogleUseCaseProvider).call();
      // State updated via auth stream listener
    } catch (e) {
      state = AuthError(e.toString());
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      final isOnline = await _ref.read(connectivityServiceProvider).isOnline;
      if (isOnline) {
        debugPrint('[AuthNotifier] Online during logout, attempting to drain sync queue...');
        await _ref.read(alarmRepositoryImplProvider).drainSyncQueue().timeout(
          const Duration(seconds: 4),
          onTimeout: () {
            debugPrint('[AuthNotifier] Sync queue draining timed out during logout.');
          },
        );
      }
    } catch (e) {
      debugPrint('[AuthNotifier] Sync queue draining failed during logout: $e');
    }

    try {
      final user = _ref.read(authStateStreamProvider).value;
      if (user != null) {
        // Run FCM token deletion in the background without blocking the logout flow
        unawaited(_ref.read(fcmServiceProvider).deleteToken(user.uid));
      }
    } catch (_) {}

    try {
      await _ref.read(notificationServiceProvider).cancelAll();
    } catch (_) {}

    try {
      await HiveService.clearAll();
    } catch (_) {}

    await _ref.read(logoutUseCaseProvider).call();
  }

  Future<void> deleteAccount() async {
    final user = _ref.read(authStateStreamProvider).value;
    if (user == null) return;

    state = const AuthLoading();
    try {
      final firestoreInstance = firestore;

      // 1. Delete all Firestore alarms for the user first (graceful catch with timeout)
      try {
        final alarmsQuery = await firestoreInstance
            .collection('users')
            .doc(user.uid)
            .collection('alarms')
            .get()
            .timeout(const Duration(seconds: 3));
        for (final doc in alarmsQuery.docs) {
          await doc.reference.delete().timeout(const Duration(seconds: 2));
        }
      } catch (e) {
        debugPrint('[AuthNotifier] Failed to delete remote alarms (offline or database not created): $e');
      }

      // 2. Delete the user document in Firestore (graceful catch with timeout)
      try {
        await firestoreInstance
            .collection('users')
            .doc(user.uid)
            .delete()
            .timeout(const Duration(seconds: 3));
      } catch (e) {
        debugPrint('[AuthNotifier] Failed to delete remote user document: $e');
      }

      // 3. Delete FCM token from Firestore in the background
      try {
        unawaited(_ref.read(fcmServiceProvider).deleteToken(user.uid));
      } catch (_) {}

      // 4. Cancel all local notifications
      try {
        await _ref.read(notificationServiceProvider).cancelAll();
      } catch (_) {}

      // 5. Clear local database boxes
      try {
        await HiveService.clearAll();
      } catch (_) {}

      // 6. Delete Firebase Auth account
      await _ref.read(deleteAccountUseCaseProvider).call();

      // Explicitly transition state to Unauthenticated on successful deletion
      state = const AuthUnauthenticated();
    } catch (e) {
      state = AuthError(e.toString());
      rethrow;
    }
  }

  Future<void> _syncUserDocument(UserEntity user) async {
    try {
      final firestoreInstance = firestore;
      await firestoreInstance.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
        'photoUrl': user.photoUrl,
        'lastSeen': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      debugPrint('[AuthNotifier] Synced user document to Firestore for ${user.uid}');
    } catch (e) {
      debugPrint('[AuthNotifier] Error syncing user document to Firestore: $e');
    }
  }
}
