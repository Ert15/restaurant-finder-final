import 'package:flutter/foundation.dart';

/// Ignores notifications after disposal while in-flight requests complete.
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
