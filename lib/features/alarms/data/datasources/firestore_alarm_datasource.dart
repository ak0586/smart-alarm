import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:smart_alarm/app/constants/app_constants.dart';
import 'package:smart_alarm/core/errors/app_exception.dart';
import 'package:smart_alarm/features/alarms/data/models/alarm_model.dart';

/// Firestore data source — real-time stream + CRUD.
class FirestoreAlarmDataSource {
  FirestoreAlarmDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> _alarmsRef(String userId) =>
      _firestore
          .collection(AppConstants.usersCollection)
          .doc(userId)
          .collection(AppConstants.alarmsCollection);

  Future<List<AlarmModel>> getAlarms(String userId) async {
    try {
      final snap = await _alarmsRef(userId)
          .orderBy(AppConstants.fieldCreatedAt, descending: true)
          .get();
      return snap.docs.map((d) => AlarmModel.fromFirestore(d)).toList();
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  Stream<List<AlarmModel>> watchAlarms(String userId) {
    return _alarmsRef(userId)
        .orderBy(AppConstants.fieldCreatedAt, descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => AlarmModel.fromFirestore(d)).toList())
        .handleError((Object e) {
          debugPrint('[FirestoreAlarmDataSource] Error in watchAlarms stream: $e');
          throw FirestoreException.unknown(e.toString());
        });
  }

  Future<void> setAlarm(String userId, AlarmModel model) async {
    try {
      final path = 'users/$userId/alarms/${model.id}';
      debugPrint('[FirestoreAlarmDataSource] Writing alarm to Firestore path: $path');
      await _alarmsRef(userId).doc(model.id).set(model.toFirestore());
      debugPrint('[FirestoreAlarmDataSource] Write completed (to local cache or server) for path: $path');
    } on FirebaseException catch (e) {
      debugPrint('[FirestoreAlarmDataSource] FirebaseException during setAlarm: ${e.code} - ${e.message}');
      throw _mapError(e);
    } catch (e) {
      debugPrint('[FirestoreAlarmDataSource] General exception during setAlarm: $e');
      rethrow;
    }
  }

  Future<void> updateFields(
    String userId,
    String alarmId,
    Map<String, dynamic> fields,
  ) async {
    try {
      await _alarmsRef(userId).doc(alarmId).update({
        ...fields,
        AppConstants.fieldUpdatedAt: FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  Future<void> deleteAlarm(String userId, String alarmId) async {
    try {
      await _alarmsRef(userId).doc(alarmId).delete();
    } on FirebaseException catch (e) {
      throw _mapError(e);
    }
  }

  static FirestoreException _mapError(FirebaseException e) {
    return switch (e.code) {
      'permission-denied' => FirestoreException.permissionDenied(),
      'not-found' => FirestoreException.notFound(),
      'unavailable' => FirestoreException.networkError(),
      _ => FirestoreException.unknown(e.message),
    };
  }
}
