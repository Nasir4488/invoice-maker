// lib/utils/device_id_generator.dart
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:crypto/crypto.dart';
import 'dart:convert';

class DeviceIdGenerator {
  static const String _deviceUserIdKey = 'device_user_id';

  static Future<String> getDeviceUserId() async {
    final prefs = await SharedPreferences.getInstance();

    // Check if we already have a device user ID
    String? existingId = prefs.getString(_deviceUserIdKey);
    if (existingId != null) {
      return existingId;
    }

    // Generate new device-based user ID
    String deviceId = await _getDeviceIdentifier();

    // Create a hash of device identifier for privacy
    var bytes = utf8.encode(deviceId);
    var digest = sha256.convert(bytes);
    String hashedId = 'device_${digest.toString().substring(0, 16)}';

    // Store for future use
    await prefs.setString(_deviceUserIdKey, hashedId);

    return hashedId;
  }

  static Future<String> _getDeviceIdentifier() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        return '${androidInfo.model}_${androidInfo.id}_${androidInfo.fingerprint}';
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        return '${iosInfo.model}_${iosInfo.identifierForVendor}_${iosInfo.systemName}';
      }
    } catch (e) {
      print('Error getting device info: $e');
    }

    // Fallback to timestamp-based ID
    return 'device_${DateTime.now().millisecondsSinceEpoch}';
  }

  // Optional: Allow user to reset device ID (fresh start)
  static Future<void> resetDeviceUserId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_deviceUserIdKey);
  }

  // Set a specific device ID (for recovery)
  static Future<void> setDeviceUserId(String deviceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_deviceUserIdKey, deviceId);
  }
}