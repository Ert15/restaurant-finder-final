/// Sealed network errors keep error handling exhaustive.
sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No connection to the server');
}

/// TLS certificate verification failed; the configured API host may be wrong.
final class TlsHandshakeException extends ApiException {
  const TlsHandshakeException()
    : super('The server certificate is not valid for this host');
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Not authorised (401)');
}

final class NotFoundException extends ApiException {
  const NotFoundException() : super('Not found (404)');
}

final class BadRequestException extends ApiException {
  const BadRequestException(this.status) : super('Request rejected ($status)');
  final int status;
}

final class ServerException extends ApiException {
  const ServerException(this.status) : super('Server error ($status)');
  final int status;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
