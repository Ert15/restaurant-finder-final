import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/storage/state/safe_notifier.dart';
import 'package:restaurant_finder/core/storage/secure_store.dart';
import 'package:restaurant_finder/features/auth/auth_repository.dart';

class AuthController extends SafeNotifier {
  AuthController(this._repo, this._store, {required bool signedIn})
    : _signedIn = signedIn;

  final AuthRepository _repo;
  final SecureStore _store;

  bool _signedIn;
  bool _busy = false;
  ApiException? _error;

  bool get signedIn => _signedIn;
  bool get busy => _busy;
  ApiException? get error => _error;

  Future<bool> login(String username, String password) async {
    if (_busy) return false; // a double tap sends ONE request (R26)
    _busy = true;
    _error = null;
    safeNotify();
    try {
      await _repo.login(username, password);
      _signedIn = true;
      return true;
    } on ApiException catch (e) {
      _error = e;
      return false;
    } finally {
      _busy = false;
      safeNotify();
    }
  }

  Future<void> logout() async {
    await _store.deleteToken();
    _signedIn = false;
    safeNotify();
  }
}
