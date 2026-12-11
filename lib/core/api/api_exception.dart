/// Everything that can go wrong with the network, as ONE sealed family (R6).
/// Dart requires all subclasses of a sealed class to be in the same file,
/// so this is the one file with several classes.
///
/// Because it is sealed, a `switch` over it must handle every case - if you
/// add a new subclass (e.g. 429), the code does not compile until every
/// switch handles it.
sealed class ApiException implements Exception {
  const ApiException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No internet, DNS failure, or the server did not answer in time.
final class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No connection to the server');
}

/// TLS certificate verification failed; the configured API host may be wrong.
final class TlsHandshakeException extends ApiException {
  const TlsHandshakeException()
    : super('The server certificate is not valid for this host');
}

/// 401 - the token is missing, wrong or expired.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Not authorised (401)');
}

/// 404 - nothing at this address.
final class NotFoundException extends ApiException {
  const NotFoundException() : super('Not found (404)');
}

/// Any other 4xx - our request was wrong.
final class BadRequestException extends ApiException {
  const BadRequestException(this.status) : super('Request rejected ($status)');
  final int status;
}

/// 5xx - the server is broken.
final class ServerException extends ApiException {
  const ServerException(this.status) : super('Server error ($status)');
  final int status;
}

/// The server answered 200 but the body is not what we expected.
final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
