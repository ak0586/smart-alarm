import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_alarm/app/app.dart';
import 'package:smart_alarm/core/services/hive_service.dart';
import 'package:smart_alarm/core/services/notification_service.dart';
import 'package:smart_alarm/core/utils/firestore_helper.dart';
import 'package:smart_alarm/firebase_options.dart';

/// Background FCM message handler — must be a top-level function.
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('[FCM] Background message: ${message.notification?.title}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Transparent status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
  ));

  // Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  try {
    await firestore.clearPersistence();
    debugPrint('[Firestore] Local persistence cache cleared successfully.');
  } catch (e) {
    debugPrint('[Firestore] Error clearing persistence cache: $e');
  }
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Hive
  await HiveService.init();

  // Notifications
  await NotificationService.instance.initialize();

  runApp(const ProviderScope(child: SmartAlarmApp()));
}
