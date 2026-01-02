import 'package:new_api_service/core/network/api_result.dart';

/// ApiResult uchun qulaylik extension
/// Pattern matching uchun
extension ApiResultExtension<T> on ApiResult<T> {
  /// Pattern matching - success yoki failure bo'yicha handle qilish
  R when<R>({
    required R Function(T data) success,
    required R Function(ApiError error) failure,
  }) {
    if (this is ApiSuccess<T>) {
      return success((this as ApiSuccess<T>).data);
    } else if (this is ApiFailure<T>) {
      return failure((this as ApiFailure<T>).error);
    }
    throw Exception('Unknown ApiResult type');
  }

  /// Success holatda datani olish
  T? get dataOrNull {
    if (this is ApiSuccess<T>) {
      return (this as ApiSuccess<T>).data;
    }
    return null;
  }

  /// Failure holatda errorni olish
  ApiError? get errorOrNull {
    if (this is ApiFailure<T>) {
      return (this as ApiFailure<T>).error;
    }
    return null;
  }

  /// Success ekanligini tekshirish
  bool get isSuccess => this is ApiSuccess<T>;

  /// Failure ekanligini tekshirish
  bool get isFailure => this is ApiFailure<T>;
}
