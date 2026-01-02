import 'package:dio/dio.dart';
import 'package:new_api_service/core/network/api_result.dart';

/// RemoteDataSource - Network layer uchun interface
/// Faqat HTTP requestlarni yuborish va ApiResult qaytarish
abstract class RemoteDataSource {
  /// GET request
  Future<ApiResult<T>> getRequest<T>(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    ResponseType? responseType,
  });

  /// POST request
  Future<ApiResult<T>> postRequest<T>(
    String url, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    ResponseType? responseType,
  });

  /// PUT request
  Future<ApiResult<T>> putRequest<T>(
    String url, {
    Object? body,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    ResponseType? responseType,
  });

  /// DELETE request
  Future<ApiResult<T>> deleteRequest<T>(
    String url, {
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    ResponseType? responseType,
  });
}