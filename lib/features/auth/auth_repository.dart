abstract interface class AuthRepository {
  /// Signs in and saves the token into secure storage.
  /// Throws ApiException when it fails.
  Future<void> login(String username, String password);
}
