/// Base exception for network errors
class NetworkException implements Exception {
  final String message;
  NetworkException(this.message);

  @override
  String toString() => message;
}

/// Exception for 400 Bad Request
class BadRequestException extends NetworkException {
  BadRequestException(super.message);
}

/// Exception for 401 Unauthorized
class UnauthorizedException extends NetworkException {
  UnauthorizedException(super.message);
}

/// Exception for 403 Forbidden
class ForbiddenException extends NetworkException {
  ForbiddenException(super.message);
}

/// Exception for 404 Not Found
class NotFoundException extends NetworkException {
  NotFoundException(super.message);
}

/// Exception for 500+ Server Errors
class ServerException extends NetworkException {
  ServerException(super.message);
}
