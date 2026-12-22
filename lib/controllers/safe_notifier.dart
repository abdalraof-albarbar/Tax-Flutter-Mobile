import 'package:flutter/foundation.dart';

/// A ChangeNotifier that ignores updates after its screen was closed.
/// A request can finish after the inspector already left the screen.
class SafeNotifier extends ChangeNotifier {
  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
