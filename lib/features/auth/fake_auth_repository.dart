import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/storage/secure_store.dart';
import 'package:restaurant_finder/features/auth/auth_repository.dart';

/// Accepts any login. Can fail on demand.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this._store, {this.delay = Duration.zero});

  final SecureStore _store;
  final Duration delay;
  ApiException? failWith;

  @override
  Future<void> login(String username, String password) async {
    if (delay != Duration.zero) await Future<void>.delayed(delay);
    final problem = failWith;
    if (problem != null) throw problem;
    await _store.saveToken('fake-token');
  }
}
