import 'package:dio/dio.dart';
import 'package:new_api_service/common/models/error_models.dart';
import 'package:new_api_service/core/error/failures.dart';

/// Server exception
class ServerException implements Exception {}

/// Cache exception
class CacheException implements Exception {}

/// Dio exceptions - DEPRECATED
/// Bu fayldan foydalanmang, ApiResult va Failure ishlatiladi
class DioExceptions implements Exception {
  DioExceptions();

  static Failure fromDioError(DioException dioError) {
    print(DateTime.now().toString());
    switch (dioError.type) {
      case DioExceptionType.cancel:
        return const NetworkFailure(message: "Request cancelled");
      case DioExceptionType.connectionTimeout:
        return const NetworkFailure(message: "Connection timeout");
      case DioExceptionType.receiveTimeout:
        return const NetworkFailure(message: "Receive timeout");
      case DioExceptionType.sendTimeout:
        return const NetworkFailure(message: "Send timeout");
      case DioExceptionType.badResponse:
        return handleError(
          dioError.response?.statusCode,
          ErrorModel.fromJson(dioError.response?.data).detail ?? '',
        );
      case DioExceptionType.connectionError:
        return const NetworkFailure(message: "Connection error");
      case DioExceptionType.badCertificate:
        return const NetworkFailure(message: "Bad certificate");
      case DioExceptionType.unknown:
        return const UnknownFailure(message: "Unknown error");
    }
  }

  static Failure handleError(int? statusCode, String error) {
    switch (statusCode) {
      case 400:
        return UnknownFailure(message: error, statusCode: statusCode);
      case 401:
        return UnauthorizedFailure(message: error, statusCode: statusCode);
      case 403:
        return ForbiddenFailure(message: error, statusCode: statusCode);
      case 422:
        return ValidationFailure(message: error, statusCode: statusCode);
      case 404:
        return NotFoundFailure(message: error, statusCode: statusCode);
      case 500:
        return ServerFailure(message: error, statusCode: statusCode);
      case 502:
        return ServerFailure(message: error, statusCode: statusCode);
      default:
        return UnknownFailure(message: error, statusCode: statusCode);
    }
  }
}
