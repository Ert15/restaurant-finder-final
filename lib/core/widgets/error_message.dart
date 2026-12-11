import 'package:restaurant_finder/core/api/api_exception.dart';

/// Human text for every kind of error. NO default branch: if a new
/// ApiException subclass appears, this stops compiling until it is handled (R6).
String messageFor(ApiException error) => switch (error) {
  NoConnectionException() =>
    'Нет интернета. Проверьте сеть и попробуйте снова.',
  TlsHandshakeException() =>
    'Сертификат API не подходит этому адресу. Проверьте адрес сервера и его сертификат.',
  UnauthorizedException() => 'Вы не вошли в аккаунт. Войдите снова.',
  NotFoundException() => 'Ничего не найдено.',
  BadRequestException(:final status) => 'Сервер отклонил запрос ($status).',
  ServerException(:final status) =>
    'Ошибка сервера ($status). Попробуйте позже.',
  BadResponseException(:final message) =>
    'Сервер прислал неожиданный ответ: $message',
};
