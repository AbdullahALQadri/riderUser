import 'package:flutter_jailbreak_detection/flutter_jailbreak_detection.dart';

/// Detects rooted/jailbroken devices and developer mode.
class DeviceSecurityService {
  /// Returns true if the device is rooted (Android) or jailbroken (iOS).
  Future<bool> isDeviceCompromised() async {
    try {
      return await FlutterJailbreakDetection.jailbroken;
    } catch (_) {
      return false;
    }
  }

  /// Returns true if developer mode is enabled on the device.
  Future<bool> isDeveloperModeEnabled() async {
    try {
      return await FlutterJailbreakDetection.developerMode;
    } catch (_) {
      return false;
    }
  }
}
