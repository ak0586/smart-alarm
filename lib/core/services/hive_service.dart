import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:smart_alarm/app/constants/app_constants.dart';

/// Initializes and exposes Hive boxes used throughout the app.
/// Call [HiveService.init] once in [main] after [Hive.initFlutter].
abstract final class HiveService {
  static late Box<Map<dynamic, dynamic>> _alarmsBox;
  static late Box<Map<dynamic, dynamic>> _pendingSyncBox;
  static late Box<dynamic> _settingsBox;

  static Box<Map<dynamic, dynamic>> get alarmsBox => _alarmsBox;
  static Box<Map<dynamic, dynamic>> get pendingSyncBox => _pendingSyncBox;
  static Box<dynamic> get settingsBox => _settingsBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    _alarmsBox = await Hive.openBox<Map<dynamic, dynamic>>(AppConstants.alarmsBox);
    _pendingSyncBox = await Hive.openBox<Map<dynamic, dynamic>>(AppConstants.pendingSyncBox);
    _settingsBox = await Hive.openBox<dynamic>(AppConstants.settingsBox);
    debugPrint('[HiveService] All boxes opened successfully.');
  }

  static Future<void> closeAll() async {
    await Hive.close();
  }

  static Future<void> clearAll() async {
    await _alarmsBox.clear();
    await _pendingSyncBox.clear();
    await _settingsBox.clear();
  }
}
