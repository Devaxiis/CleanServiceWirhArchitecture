/// REPOSITORY LAYER - ISHLATISH NAMUNASI
/// 
/// Bu misol API bilan ishlashni ko'rsatadi

import 'package:new_api_service/core/error/failures.dart';
import 'package:new_api_service/core/network/api_result.dart';
import 'package:new_api_service/core/network/api_result_extension.dart';
import 'package:new_api_service/data/data_sources/remote_data_sources.dart';
import 'package:new_api_service/domain/repositories/repositories.dart';

/// MISOL: User entity
class User {
  final int id;
  final String name;
  final String email;

  User({
    required this.id,
    required this.name,
    required this.email,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
    );
  }
}

/// MISOL: Repository implementation
class UserRepositoryExample extends Repository {
  final RemoteDataSource remoteDataSource;

  UserRepositoryExample({required this.remoteDataSource});

  /// GET request misoli
  Future<Either<Failure, User>> getUser(String id) async {
    final result = await remoteDataSource.getRequest<Map<String, dynamic>>(
      '/users/$id',
    );

    return result.when(
      success: (data) {
        try {
          final user = User.fromJson(data);
          return Right(user);
        } catch (e) {
          return Left(UnknownFailure(message: 'Parse error: $e'));
        }
      },
      failure: (error) => Left(_mapApiErrorToFailure(error)),
    );
  }

  /// POST request misoli
  Future<Either<Failure, User>> createUser({
    required String name,
    required String email,
  }) async {
    final result = await remoteDataSource.postRequest<Map<String, dynamic>>(
      '/users',
      body: {
        'name': name,
        'email': email,
      },
    );

    return result.when(
      success: (data) {
        try {
          final user = User.fromJson(data);
          return Right(user);
        } catch (e) {
          return Left(UnknownFailure(message: 'Parse error: $e'));
        }
      },
      failure: (error) => Left(_mapApiErrorToFailure(error)),
    );
  }

  /// PUT request misoli
  Future<Either<Failure, User>> updateUser({
    required String id,
    required String name,
  }) async {
    final result = await remoteDataSource.putRequest<Map<String, dynamic>>(
      '/users/$id',
      body: {'name': name},
    );

    return result.when(
      success: (data) {
        try {
          final user = User.fromJson(data);
          return Right(user);
        } catch (e) {
          return Left(UnknownFailure(message: 'Parse error: $e'));
        }
      },
      failure: (error) => Left(_mapApiErrorToFailure(error)),
    );
  }

  /// DELETE request misoli
  Future<Either<Failure, bool>> deleteUser(String id) async {
    final result = await remoteDataSource.deleteRequest<dynamic>(
      '/users/$id',
    );

    return result.when(
      success: (_) => const Right(true),
      failure: (error) => Left(_mapApiErrorToFailure(error)),
    );
  }

  /// ApiError'ni Failure'ga map qilish
  Failure _mapApiErrorToFailure(ApiError error) {
    final statusCode = error.statusCode;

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
        return ForbiddenFailure(
          message: error.message,
          statusCode: statusCode,
        );

      case 404:
        return NotFoundFailure(
          message: error.message,
          statusCode: statusCode,
        );

      case 422:
        final errors = error.data is Map<String, dynamic>
            ? error.data as Map<String, dynamic>
            : null;
        return ValidationFailure(
          message: error.message,
          statusCode: statusCode,
          errors: errors,
        );

      case >= 500:
        return ServerFailure(
          message: error.message,
          statusCode: statusCode,
        );

      default:
        return UnknownFailure(
          message: error.message,
          statusCode: statusCode,
        );
    }
  }
}

/// Either class - dartz package'siz
sealed class Either<L, R> {
  const Either();
}

class Left<L, R> extends Either<L, R> {
  final L value;
  const Left(this.value);
}

class Right<L, R> extends Either<L, R> {
  final R value;
  const Right(this.value);
}

/// Either extension
extension EitherExtension<L, R> on Either<L, R> {
  T fold<T>(T Function(L) left, T Function(R) right) {
    if (this is Left<L, R>) {
      return left((this as Left<L, R>).value);
    } else {
      return right((this as Right<L, R>).value);
    }
  }

  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;
}
