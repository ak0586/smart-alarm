import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_alarm/core/utils/firestore_helper.dart';
import 'package:smart_alarm/features/auth/presentation/providers/auth_provider.dart';

/// Service responsible for managing Firebase Cloud Messaging (FCM) permissions,
/// token registration, token refresh events, and Firestore synchronization.
class FcmService {
  FcmService(this._messaging, this._firestore, this._ref);

  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;
  final Ref _ref;

  /// Initializes permissions requests, updates tokens on startup/login,
  /// and listens to token refresh events.
  Future<void> initialize() async {
    // Request permission from the user
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('[FcmService] Notification permissions granted.');
      await _uploadToken();
    } else {
      debugPrint('[FcmService] Notification permissions denied.');
    }

    // Listen to token refresh events
    _messaging.onTokenRefresh.listen((token) async {
      debugPrint('[FcmService] Token refreshed: $token');
      await _uploadToken(token: token);
    });

    // Listen to auth state changes to upload token when user logs in
    _ref.listen<AsyncValue<dynamic>>(
      authStateStreamProvider,
      (prev, next) async {
        final user = next.value;
        if (user != null) {
          debugPrint('[FcmService] User authenticated, syncing FCM token...');
          await _uploadToken();
        }
      },
    );
  }

  /// Retrieves the current token and uploads it to user's tokens subcollection.
  Future<void> _uploadToken({String? token}) async {
    try {
      final user = _ref.read(authStateStreamProvider).value;
      if (user == null) return;

      final actualToken = token ?? await _messaging.getToken();
      if (actualToken == null) return;

      debugPrint('[FcmService] Syncing FCM token to Firestore...');
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('tokens')
          .doc(actualToken)
          .set({
        'token': actualToken,
        'platform': Platform.isAndroid ? 'android' : 'ios',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[FcmService] Error uploading FCM token to Firestore: $e');
    }
  }

  /// Deletes the FCM token registration document from Firestore (called during logout).
  Future<void> deleteToken(String userId) async {
    try {
      final token = await _messaging.getToken();
      if (token == null) return;
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('tokens')
          .doc(token)
          .delete();
      debugPrint('[FcmService] FCM token successfully removed from Firestore.');
    } catch (e) {
      debugPrint('[FcmService] Error deleting FCM token from Firestore: $e');
    }
  }
}

/// Provider for FcmService.
final fcmServiceProvider = Provider<FcmService>((ref) {
  return FcmService(
    FirebaseMessaging.instance,
    firestore,
    ref,
  );
});
