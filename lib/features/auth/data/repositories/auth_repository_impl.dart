import 'package:smart_alarm/features/auth/data/datasources/firebase_auth_datasource.dart';
import 'package:smart_alarm/features/auth/domain/entities/user_entity.dart';
import 'package:smart_alarm/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._dataSource);

  final FirebaseAuthDataSource _dataSource;

  @override
  Stream<UserEntity?> get authStateChanges => _dataSource.authStateChanges;

  @override
  UserEntity? get currentUser => _dataSource.currentUser;

  @override
  Future<UserEntity> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) =>
      _dataSource.signIn(email: email, password: password);

  @override
  Future<UserEntity> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) =>
      _dataSource.register(email: email, password: password);

  @override
  Future<void> sendPasswordResetEmail(String email) =>
      _dataSource.sendPasswordReset(email);

  @override
  Future<void> signOut() => _dataSource.signOut();

  @override
  Future<UserEntity> signInWithGoogle() => _dataSource.signInWithGoogle();

  @override
  Future<void> deleteAccount() => _dataSource.deleteAccount();
}
