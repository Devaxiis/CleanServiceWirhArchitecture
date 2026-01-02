import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:new_api_service/core/network/api_result.dart';
import 'package:new_api_service/data/data_sources/remote_data_sources.dart';

/// RemoteDataSourceImpl - Network layer implementation
/// MAS'ULIYAT:
/// 1. HTTP request yuborish
/// 2. DioException'ni ushlash
/// 3. ApiResult qaytarish (ApiSuccess yoki ApiFailure)
///
/// QILMASLIGI KERAK:
/// - Status code bo'yicha qaror qabul qilish
/// - Business logic
/// - UI logic
class RemoteDataSourceImpl extends RemoteDataSource {
  final Dio dio;

  RemoteDataSourceImpl({required this.dio});

  @override
  Future<ApiResult<T>> getRequest<T>(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    ResponseType? responseType,
  }) async {
    try {
      final response = await dio.get(
        url,
        queryParameters: query,
        options: Options(headers: headers, responseType: responseType),
      );

      return ApiSuccess<T>(response.data as T);
    } on DioException catch (e) {
      log('DioException in GET $url: ${e.message}', name: 'RemoteDataSource');
      return ApiFailure<T>(_handleDioException(e));
    } catch (e) {
      log('Unknown error in GET $url: $e', name: 'RemoteDataSource');
      return ApiFailure<T>(
        ApiError(message: 'Unexpected error: $e', statusCode: null),
      );
    }
  }

  @override
  Future<ApiResult<T>> postRequest<T>(
    String url, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    ResponseType? responseType,
  }) async {
    try {
      final response = await dio.post(
        url,
        data: body,
        queryParameters: query,
        options: Options(headers: headers, responseType: responseType),
      );

      return ApiSuccess<T>(response.data as T);
    } on DioException catch (e) {
      log('DioException in POST $url: ${e.message}', name: 'RemoteDataSource');
      return ApiFailure<T>(_handleDioException(e));
    } catch (e) {
      log('Unknown error in POST $url: $e', name: 'RemoteDataSource');
      return ApiFailure<T>(
        ApiError(message: 'Unexpected error: $e', statusCode: null),
      );
    }
  }

  @override
  Future<ApiResult<T>> putRequest<T>(
    String url, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    ResponseType? responseType,
  }) async {
    try {
      final response = await dio.put(
        url,
        data: body,
        queryParameters: query,
        options: Options(headers: headers, responseType: responseType),
      );

      return ApiSuccess<T>(response.data as T);
    } on DioException catch (e) {
      log('DioException in PUT $url: ${e.message}', name: 'RemoteDataSource');
      return ApiFailure<T>(_handleDioException(e));
    } catch (e) {
      log('Unknown error in PUT $url: $e', name: 'RemoteDataSource');
      return ApiFailure<T>(
        ApiError(message: 'Unexpected error: $e', statusCode: null),
      );
    }
  }

  @override
  Future<ApiResult<T>> deleteRequest<T>(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    ResponseType? responseType,
  }) async {
    try {
      final response = await dio.delete(
        url,
        queryParameters: query,
        options: Options(headers: headers, responseType: responseType),
      );

      return ApiSuccess<T>(response.data as T);
    } on DioException catch (e) {
      log(
        'DioException in DELETE $url: ${e.message}',
        name: 'RemoteDataSource',
      );
      return ApiFailure<T>(_handleDioException(e));
    } catch (e) {
      log('Unknown error in DELETE $url: $e', name: 'RemoteDataSource');
      return ApiFailure<T>(
        ApiError(message: 'Unexpected error: $e', statusCode: null),
      );
    }
  }

  /// DioException'ni ApiError'ga aylantirish
  /// Faqat texnik ma'lumotlarni saqlaydi
  ApiError _handleDioException(DioException e) {
    final statusCode = e.response?.statusCode;
    final data = e.response?.data;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiError(
          statusCode: statusCode,
          message: 'Connection timeout',
          data: data,
        );

      case DioExceptionType.connectionError:
        return ApiError(
          statusCode: statusCode,
          message: 'No internet connection',
          data: data,
        );

      case DioExceptionType.badResponse:
        return ApiError(
          statusCode: statusCode,
          message: e.response?.statusMessage ?? 'Bad response from server',
          data: data,
        );

      case DioExceptionType.cancel:
        return ApiError(
          statusCode: statusCode,
          message: 'Request cancelled',
          data: data,
        );

      default:
        return ApiError(
          statusCode: statusCode,
          message: e.message ?? 'Network error',
          data: data,
        );
    }
  }
}
