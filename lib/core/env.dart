/// The ONLY file that reads --dart-define values (R41).
class Env {
  const Env._();

  /// dev / prod
  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  /// Host of the restaurants catalogue API (your original Sandyq API).
  static const String catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'sandyq.dev.qrpay.kz',
  );

  /// Path of the catalogue list.
  static const String cataloguePath = String.fromEnvironment(
    'CATALOGUE_PATH',
    defaultValue: '/api/items',
  );

  /// Host of YOUR mock CRUD backend for "My visits" (MockAPI.io), no "https://".
  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'REPLACE_ME.mockapi.io',
  );

  /// Path prefix of the mock backend. Empty: the MockAPI project has no
  /// prefix, so the list lives at `https://HOST/visits`.
  static const String basePath = String.fromEnvironment(
    'API_PATH',
    defaultValue: '',
  );

  /// true -> the whole app runs on Fake... repositories, no network.
  static const bool useFakes = bool.fromEnvironment('USE_FAKES');
}
