sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

final class NoConnectionException extends ApiException {
  const NoConnectionException() : super('No internet connection');
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Unauthorized. Please sign in again.');
}

final class NotFoundException extends ApiException {
  const NotFoundException() : super('Resource not found');
}

final class ClientException extends ApiException {
  const ClientException(this.statusCode) : super('Request failed: $statusCode');

  final int statusCode;
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode) : super('Server error: $statusCode');

  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
