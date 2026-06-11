import 'package:smart_alarm/features/auth/domain/entities/user_entity.dart';

/// Contract for authentication operations.
/// Implementations live in the data layer.
abstract class AuthRepository {
  /// Stream that emits the current user, or null when signed out.
  Stream<UserEntity?> get authStateChanges;

  /// Currently signed-in user, or null.
  UserEntity? get currentUser;

  Future<UserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<UserEntity> createUserWithEmailAndPassword({
    required String email,
    required String password,
  });

  Future<void> sendPasswordResetEmail(String email);

  Future<void> signOut();

  Future<UserEntity> signInWithGoogle();

  Future<void> deleteAccount();
}
