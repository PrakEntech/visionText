import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/calibration_result.dart';

class StorageService {
  static const String _keyResult = 'calibration_result';

  Future<void> saveResult(CalibrationResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(result.toJson());
    await prefs.setString(_keyResult, jsonString);
  }

  Future<CalibrationResult?> loadResult() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_keyResult);
    if (jsonString == null) return null;

    try {
      final Map<String, dynamic> data = jsonDecode(jsonString);
      return CalibrationResult.fromJson(data);
    } catch (e) {
      return null;
    }
  }

  Future<void> clearResult() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyResult);
  }
}
