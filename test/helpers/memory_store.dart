import 'package:restaurant_finder/core/storage/secure_store.dart';

/// SecureStore that keeps the token in memory (no phone needed in tests).
class MemoryStore extends SecureStore {
  MemoryStore([this.token]);

  String? token;

  @override
  Future<String?> readToken() async => token;

  @override
  Future<void> saveToken(String token) async => this.token = token;

  @override
  Future<void> deleteToken() async => token = null;
}
