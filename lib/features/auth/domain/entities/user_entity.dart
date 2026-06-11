import 'package:equatable/equatable.dart';

/// Immutable domain-level user entity. No Firebase types leak here.
class UserEntity extends Equatable {
  const UserEntity({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;

  UserEntity copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
  }) =>
      UserEntity(
        uid: uid ?? this.uid,
        email: email ?? this.email,
        displayName: displayName ?? this.displayName,
        photoUrl: photoUrl ?? this.photoUrl,
      );

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl];

  @override
  String toString() =>
      'UserEntity(uid: $uid, email: $email, displayName: $displayName)';
}
