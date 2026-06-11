import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:smart_alarm/core/errors/app_exception.dart';
import 'package:smart_alarm/features/auth/domain/entities/user_entity.dart';

/// Firebase Auth data source — converts raw Firebase results/errors
/// into domain types and [AppException]s.
class FirebaseAuthDataSource {
  FirebaseAuthDataSource(this._auth);

  final FirebaseAuth _auth;

  Stream<UserEntity?> get authStateChanges =>
      _auth.authStateChanges().map(_mapUser);

  UserEntity? get currentUser => _mapUser(_auth.currentUser);

  Future<UserEntity> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _mapUser(cred.user)!;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  Future<UserEntity> register({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return _mapUser(cred.user)!;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn().disconnect();
    } catch (_) {
      try {
        await GoogleSignIn().signOut();
      } catch (_) {}
    }
    await _auth.signOut();
  }

  Future<UserEntity> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        throw const AuthException('Google sign-in cancelled by user');
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return _mapUser(userCredential.user)!;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    } catch (e) {
      if (e is AppException) rethrow;
      throw AuthException.unknown(e.toString());
    }
  }

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      try {
        await GoogleSignIn().disconnect();
      } catch (_) {
        try {
          await GoogleSignIn().signOut();
        } catch (_) {}
      }
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  static UserEntity? _mapUser(User? user) {
    if (user == null) return null;
    return UserEntity(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  static AuthException _mapFirebaseError(FirebaseAuthException e) {
    return switch (e.code) {
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        AuthException.invalidCredentials(),
      'email-already-in-use' => AuthException.emailAlreadyInUse(),
      'weak-password' => AuthException.weakPassword(),
      'too-many-requests' => AuthException.tooManyRequests(),
      'network-request-failed' => AuthException.networkError(),
      'requires-recent-login' => AuthException.requiresRecentLogin(),
      _ => AuthException.unknown(e.message),
    };
  }
}
