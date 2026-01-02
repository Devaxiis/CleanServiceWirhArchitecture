import 'dart:io';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:new_api_service/core/constants/api_constants.dart';
import 'package:new_api_service/core/network/dio_interceptors.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

/// DioClient - Markazlashgan Dio konfiguratsiya
/// Barcha HTTP requestlar uchun yagona manba
class DioClient {
  late final Dio dio;

  DioClient() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),  
        receiveTimeout: const Duration(seconds: 30),  
        sendTimeout: const Duration(seconds: 30),     
        contentType: 'application/json',
        responseType: ResponseType.json,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    )..interceptors.addAll([
        AuthorizationInterceptor(),
        PrettyDioLogger(
          requestHeader: true,
          requestBody: true,
          responseHeader: false,
          responseBody: true,
          error: true,
          compact: true,
          maxWidth: 90,
        ),
      ]);

    // TCP ulanishni optimallashtirish
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient();
        client.idleTimeout = const Duration(seconds: 15);
        client.connectionTimeout = const Duration(seconds: 5);
        return client;
      },
    );
  }
}


