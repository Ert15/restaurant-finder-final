class Env {
  const Env._();

  static const String name = String.fromEnvironment('ENV', defaultValue: 'dev');

  static const String catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'sandyq.dev.qrpay.kz',
  );

  static const String cataloguePath = String.fromEnvironment(
    'CATALOGUE_PATH',
    defaultValue: '/api/items',
  );

  static const String host = String.fromEnvironment(
    'API_HOST',
    defaultValue: 'REPLACE_ME.mockapi.io',
  );

  static const String basePath = String.fromEnvironment(
    'API_PATH',
    defaultValue: '',
  );

  static const bool useFakes = bool.fromEnvironment('USE_FAKES');
}
