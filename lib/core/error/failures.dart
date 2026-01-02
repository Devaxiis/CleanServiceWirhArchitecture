/// Failure - Application darajasidagi xato
/// Repository layer ApiError'ni Failure'ga map qiladi
/// UI bu turlarni user-friendly message'ga aylantiradi
sealed class Failure {
  final String message;
  final int? statusCode;

  const Failure({required this.message, this.statusCode});
}

/// 401 - Token eskirgan yoki yo'q
class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({String message = 'Unauthorized', int? statusCode})
    : super(message: message, statusCode: statusCode);
}

/// 403 - Ruxsat yo'q
class ForbiddenFailure extends Failure {
  const ForbiddenFailure({String message = 'Forbidden', int? statusCode})
    : super(message: message, statusCode: statusCode);
}

/// 404 - Topilmadi
class NotFoundFailure extends Failure {
  const NotFoundFailure({String message = 'Not Found', int? statusCode})
    : super(message: message, statusCode: statusCode);
}

/// 422 - Validation xatosi
class ValidationFailure extends Failure {
  final Map<String, dynamic>? errors; // Backend qaytargan field errors

  const ValidationFailure({
    String message = 'Validation Error',
    int? statusCode,
    this.errors,
  }) : super(message: message, statusCode: statusCode);
}

/// 500+ - Server xatosi
class ServerFailure extends Failure {
  const ServerFailure({String message = 'Server Error', int? statusCode})
    : super(message: message, statusCode: statusCode);
}

/// Network xatosi - Internet yo'q, timeout va hokazo
class NetworkFailure extends Failure {
  const NetworkFailure({String message = 'Network Error'})
    : super(message: message);
}

/// Noma'lum xato - Default fallback
class UnknownFailure extends Failure {
  const UnknownFailure({String message = 'Unknown Error', int? statusCode})
    : super(message: message, statusCode: statusCode);
}
