class ServerException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;

  const ServerException({
    required this.message,
    this.statusCode,
    this.errorCode,
  });

  @override
  String toString() =>
      'ServerException: $message (code: $statusCode, errorCode: $errorCode)';
}

class CacheException implements Exception {
  final String message;

  const CacheException({required this.message});

  @override
  String toString() => 'CacheException: $message';
}

class UnauthorizedException implements Exception {
  final String message;
  final String? errorCode;

  const UnauthorizedException({
    this.message = 'Session expired or invalid credentials',
    this.errorCode,
  });

  @override
  String toString() =>
      'UnauthorizedException: $message (errorCode: $errorCode)';
}

class NetworkException implements Exception {
  final String message;

  const NetworkException({
    this.message = 'Network error. Please check your internet connection.',
  });

  @override
  String toString() => 'NetworkException: $message';
}

class RateLimitException implements Exception {
  final String message;

  const RateLimitException({
    this.message = 'Too many attempts. Please wait a few minutes and try again.',
  });

  @override
  String toString() => 'RateLimitException: $message';
}

class ForbiddenException implements Exception {
  final String message;
  final String? errorCode;

  const ForbiddenException({
    this.message = 'You no longer have access to this action.',
    this.errorCode,
  });

  @override
  String toString() =>
      'ForbiddenException: $message (errorCode: $errorCode)';
}
