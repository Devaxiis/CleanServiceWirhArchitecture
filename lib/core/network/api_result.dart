/// ApiResult - Remote Data Source uchun natija turi
/// Faqat texnik qatlamda ishlatiladi (Data Source layer)
sealed class ApiResult<T> {
  const ApiResult();
}

/// Muvaffaqiyatli natija - Backend to'g'ri javob qaytardi
class ApiSuccess<T> extends ApiResult<T> {
  final T data;

  const ApiSuccess(this.data);
}

/// Xatolik natija - Backend yoki network xatosi
class ApiFailure<T> extends ApiResult<T> {
  final ApiError error;

  const ApiFailure(this.error);
}

/// ApiError - Texnik xato modeli
/// Faqat backenddan kelgan xom ma'lumotni saqlaydi
class ApiError {
  final int? statusCode;
  final String message;
  final dynamic data; // Backend qaytargan qo'shimcha ma'lumot

  const ApiError({this.statusCode, required this.message, this.data});

  @override
  String toString() => 'ApiError(statusCode: $statusCode, message: $message)';
}
