import 'package:restaurant_finder/core/api/api_client.dart';
import 'package:restaurant_finder/core/api/api_exception.dart';
import 'package:restaurant_finder/core/json_fields.dart';
import 'package:restaurant_finder/core/storage/secure_store.dart';
import 'package:restaurant_finder/features/auth/auth_repository.dart';

/// Real sign-in against https://dummyjson.com/auth/login
/// (test account: emilys / emilyspass).
class HttpAuthRepository implements AuthRepository {
  HttpAuthRepository(this._api, this._store);

  final ApiClient _api;
  final SecureStore _store;

  @override
  Future<void> login(String username, String password) async {
    final json = await _api.post('/auth/login', {
      'username': username,
      'password': password,
    });
    try {
      final token = requiredField<String>(
        asJsonMap(json, 'Login'),
        'accessToken',
      );
      await _store.saveToken(token);
    } on FormatException catch (e) {
      throw BadResponseException('Login: ${e.message}');
    }
  }
}
