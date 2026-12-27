import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Keeps the phone screen on. The Android side is in MainActivity.kt.
class ScreenService {
  static const _channel = MethodChannel('tax_inspector_mobile/screen');

  Future<void> keepOn(bool isOn) async {
    try {
      await _channel.invokeMethod<void>('keepOn', isOn);
    } on PlatformException catch (error) {
      // The way still works; only the screen may turn off by itself.
      debugPrint('Keeping the screen on failed: $error');
    }
  }
}
