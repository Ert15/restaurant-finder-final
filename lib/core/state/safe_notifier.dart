import 'package:flutter/foundation.dart';

/// A ChangeNotifier that ignores notifyListeners() after dispose().
/// This is how we "cancel" a request when the user leaves the screen
/// mid-flight: the answer arrives, nobody is listening, the console stays
/// clean (R12).
class SafeNotifier extends ChangeNotifier {
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @protected
  void safeNotify() {
    if (!_disposed) notifyListeners();
  }
}
