import 'package:dio/dio.dart';
import 'package:new_api_service/common/extensions/app_logs.dart';


class AuthorizationInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // final storage = di<LocalStorage>();
    // final token = storage.getToken();
    
    // if (token.isNotEmpty) {
    //   options.headers['Authorization'] = 'Bearer $token';
    // }
    handler.next(options);
  }
  
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    // ✅ Log faqat status code
    l_w("${response.statusCode}", name: "Response Status");
    
    // ❌ 401 check olib tashlandi - bu yerda hech qachon bo'lmaydi
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    // ✅ Safe navigation bilan
    final statusCode = err.response?.statusCode;
    l_w("$statusCode", name: "Error Status Code");
    
    // ✅ Faqat shu yerda 401 tekshiriladi
    if (statusCode == 401) {
      // final storage = di<LocalStorage>();
      // await storage.clearToken();
      
      // final context = navigatorKey.currentContext;
      // if (context != null && context.mounted) {
      //   context.go(Routes.login);
      // }
    }
    
    handler.next(err);
  }
}
