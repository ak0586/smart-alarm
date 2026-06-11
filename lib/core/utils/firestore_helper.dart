import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Helper to get the correct Firestore instance.
/// Connects to the database named 'default' if it exists, otherwise falls back to the default instance.
FirebaseFirestore get firestore {
  try {
    return FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'default',
    );
  } catch (e) {
    debugPrint('[FirestoreHelper] Error obtaining instance for databaseId default: $e. Falling back to default instance.');
    return FirebaseFirestore.instance;
  }
}
