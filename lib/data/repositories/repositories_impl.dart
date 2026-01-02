import 'package:new_api_service/core/error/failures.dart';
import 'package:new_api_service/core/network/api_result.dart';
import 'package:new_api_service/data/data_sources/remote_data_sources.dart';
import 'package:new_api_service/domain/repositories/repositories.dart';

/// RepositoryImpl - Repository pattern implementation
/// MAS'ULIYAT:
/// 1. ApiResult'ni qabul qilish
/// 2. ApiError'ni Failure'ga map qilish
/// 3. Status code bo'yicha qaror qabul qilish
/// 4. Domain modellarni qaytarish
class RepositoryImpl extends Repository {
  final RemoteDataSource remoteDataSource;

  RepositoryImpl({required this.remoteDataSource});

  /// ApiError'ni Failure'ga map qilish
  /// Bu yerda status code bo'yicha qaror qabul qilinadi
  Failure _mapApiErrorToFailure(ApiError error) {
    final statusCode = error.statusCode;

    // Status code bo'yicha aniq Failure turini qaytarish
    if (statusCode == null) {
      return NetworkFailure(message: error.message);
    }

    switch (statusCode) {
      case 401:
        return UnauthorizedFailure(
          message: error.message,
          statusCode: statusCode,
        );

      case 403:
        return ForbiddenFailure(message: error.message, statusCode: statusCode);

      case 404:
        return NotFoundFailure(message: error.message, statusCode: statusCode);

      case 422:
        // Validation xatosi - backend field errors qaytarishi mumkin
        final errors = error.data is Map<String, dynamic>
            ? error.data as Map<String, dynamic>
            : null;
        return ValidationFailure(
          message: error.message,
          statusCode: statusCode,
          errors: errors,
        );

      case >= 500:
        return ServerFailure(message: error.message, statusCode: statusCode);

      default:
        return UnknownFailure(message: error.message, statusCode: statusCode);
    }
  }

  // MISOL METHOD - Sizning API'ingizga mos methodlar yozasiz
  //
  // Future<Either<Failure, User>> getUser(String id) async {
  //   final result = await remoteDataSource.getRequest<Map<String, dynamic>>(
  //     '/users/$id',
  //   );
  //
  //   return result.when(
  //     success: (data) {
  //       try {
  //         final user = User.fromJson(data);
  //         return Right(user);
  //       } catch (e) {
  //         return Left(UnknownFailure(message: 'Parse error: $e'));
  //       }
  //     },
  //     failure: (error) => Left(_mapApiErrorToFailure(error)),
  //   );
  // }
}
