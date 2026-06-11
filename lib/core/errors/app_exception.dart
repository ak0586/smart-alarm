import 'package:smart_alarm/app/constants/app_strings.dart';

/// Sealed hierarchy of domain-level exceptions.
/// All repository implementations must convert raw exceptions into these types.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => 'AppException($message)';
}

// ── Authentication ────────────────────────────────────────────────────────────

final class AuthException extends AppException {
  const AuthException(super.message);

  factory AuthException.invalidCredentials() =>
      const AuthException(AppStrings.authInvalidCredentials);

  factory AuthException.userNotFound() =>
      const AuthException(AppStrings.authUserNotFound);

  factory AuthException.emailAlreadyInUse() =>
      const AuthException(AppStrings.authEmailInUse);

  factory AuthException.weakPassword() =>
      const AuthException(AppStrings.authWeakPassword);

  factory AuthException.tooManyRequests() =>
      const AuthException(AppStrings.authTooManyRequests);

  factory AuthException.networkError() =>
      const AuthException(AppStrings.authNetworkError);

  factory AuthException.requiresRecentLogin() =>
      const AuthException('This operation requires recent authentication. Please log out, sign in again, and try deleting your account.');

  factory AuthException.unknown([String? detail]) =>
      AuthException(detail ?? AppStrings.authGenericError);
}

// ── Firestore ─────────────────────────────────────────────────────────────────

final class FirestoreException extends AppException {
  const FirestoreException(super.message);

  factory FirestoreException.permissionDenied() =>
      const FirestoreException('Permission denied. Please sign in again.');

  factory FirestoreException.notFound() =>
      const FirestoreException('Requested document not found.');

  factory FirestoreException.networkError() =>
      const FirestoreException(AppStrings.networkError);

  factory FirestoreException.unknown([String? detail]) =>
      FirestoreException(detail ?? AppStrings.genericError);
}

// ── Network ───────────────────────────────────────────────────────────────────

final class NetworkException extends AppException {
  const NetworkException([super.message = AppStrings.networkError]);
}

// ── Notification ──────────────────────────────────────────────────────────────

final class NotificationException extends AppException {
  const NotificationException(super.message);

  factory NotificationException.permissionDenied() =>
      const NotificationException('Notification permission denied. Enable it in settings.');

  factory NotificationException.scheduleFailed(String id) =>
      NotificationException('Failed to schedule alarm $id.');
}

// ── Storage ───────────────────────────────────────────────────────────────────

final class StorageException extends AppException {
  const StorageException(super.message);

  factory StorageException.readFailed() =>
      const StorageException('Failed to read local data.');

  factory StorageException.writeFailed() =>
      const StorageException('Failed to save local data.');
}
