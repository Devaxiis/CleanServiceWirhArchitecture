# 📚 CLEAN ARCHITECTURE - DATA SOURCE VA REPOSITORY YO'RIQNOMASI

## 🏗️ Arxitektura Tuzilishi

```
lib/
├── core/
│   ├── network/
│   │   ├── api_result.dart          # ApiResult, ApiSuccess, ApiFailure
│   │   ├── api_result_extension.dart # Helper extensionlar
│   │   └── dio_client.dart          # Dio konfiguratsiya
│   ├── error/
│   │   └── failures.dart            # Application xatolari
│   └── constants/
│       └── api_constants.dart
├── data/
│   ├── data_sources/
│   │   ├── remote_data_sources.dart       # Abstract class
│   │   └── remote_data_sources_impl.dart  # Implementation
│   └── repositories/
│       ├── repositories_impl.dart         # Repository implementation
│       └── repository_example.dart        # Misol
├── domain/
│   └── repositories/
│       └── repositories.dart              # Repository interface
├── presentation/
│   └── example/
│       └── user_bloc_example.dart         # UI layer misoli
└── di/
    └── injection.dart                     # Dependency Injection
```

---

## 1️⃣ REMOTE DATA SOURCE

### ✅ MAS'ULIYATLARI

- Dio orqali HTTP request yuborish
- Backenddan javob olish
- `DioException` va texnik xatolarni ushlash
- `ApiResult` qaytarish (`ApiSuccess` yoki `ApiFailure`)

### ❌ QILMASLIGI KERAK

- Status code bo'yicha qaror qabul qilish
- Business logic
- UI logic yoki localization
- Navigation, logout kabi qarorlar

### 📝 Kod namunasi

```dart
@override
Future<ApiResult<T>> getRequest<T>(String url) async {
  try {
    final response = await dio.get(url);
    return ApiSuccess<T>(response.data as T);
  } on DioException catch (e) {
    return ApiFailure<T>(_handleDioException(e));
  }
}
```

---

## 2️⃣ API RESULT

`ApiResult` - Data Source qatlamining natija turi.

```dart
sealed class ApiResult<T> {}

class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  const ApiSuccess(this.data);
}

class ApiFailure<T> extends ApiResult<T> {
  final ApiError error;
  const ApiFailure(this.error);
}
```

### Pattern Matching

```dart
result.when(
  success: (data) => print('Success: $data'),
  failure: (error) => print('Error: ${error.message}'),
);
```

---

## 3️⃣ API ERROR

`ApiError` - Faqat texnik xato ma'lumotlarini saqlaydi.

```dart
class ApiError {
  final int? statusCode;
  final String message;
  final dynamic data;
}
```

- Backend xom ma'lumotini saqlaydi
- Qaror qabul qilmaydi
- UI ga ko'rsatilmaydi

---

## 4️⃣ REPOSITORY

Repository - Network va Application logic o'rtasidagi ko'prik.

### ✅ MAS'ULIYATLARI

- `ApiResult` qabul qilish
- `ApiError`ni `Failure`ga map qilish
- Status code bo'yicha qaror qabul qilish
- Domain modellarni qaytarish

### 📝 Kod namunasi

```dart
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
        return Left(UnknownFailure(message: 'Parse error'));
      }
    },
    failure: (error) => Left(_mapApiErrorToFailure(error)),
  );
}
```

### Status Code Mapping

```dart
Failure _mapApiErrorToFailure(ApiError error) {
  switch (error.statusCode) {
    case 401:
      return UnauthorizedFailure();
    case 422:
      return ValidationFailure(errors: error.data);
    case >= 500:
      return ServerFailure();
    default:
      return UnknownFailure();
  }
}
```

---

## 5️⃣ FAILURE

`Failure` - Application darajasidagi xato.

```dart
sealed class Failure {
  final String message;
  final int? statusCode;
}

class UnauthorizedFailure extends Failure {}    // 401
class ValidationFailure extends Failure {}      // 422
class ServerFailure extends Failure {}          // 500+
class NetworkFailure extends Failure {}         // No internet
```

---

## 6️⃣ UI LAYER

UI da `Failure`ni user-friendly message'ga aylantiring.

```dart
String _getFailureMessage(Failure failure) {
  return switch (failure) {
    UnauthorizedFailure() => 'Iltimos, qaytadan tizimga kiring',
    ValidationFailure() => 'Validatsiya xatosi',
    ServerFailure() => 'Server xatosi',
    NetworkFailure() => 'Internet aloqasi yo\'q',
    _ => 'Noma\'lum xato',
  };
}
```

---

## 7️⃣ DATA FLOW

### Muvaffaqiyatli flow

```
UI → Repository → Data Source → Backend
                                    ↓
UI ← Domain Model ← Success ← 200 OK
```

### Xatolik flow

```
Backend → DioException → ApiError → ApiFailure
                                        ↓
UI ← User Message ← Failure ← Repository
```

---

## 8️⃣ DEPENDENCY INJECTION

```dart
Future<void> initializeDependencies() async {
  // Network
  di.registerLazySingleton<DioClient>(() => DioClient());

  // Data Source
  di.registerLazySingleton<RemoteDataSource>(
    () => RemoteDataSourceImpl(dio: di<DioClient>().dio),
  );

  // Repository
  di.registerLazySingleton<Repository>(
    () => RepositoryImpl(remoteDataSource: di()),
  );
}
```

---

## 9️⃣ ASOSIY PRINSIP

### **Data Source bilmaydi, Repository hal qiladi, UI ko'rsatadi**

| Layer        | Mas'uliyat                          | Natija       |
| ------------ | ----------------------------------- | ------------ |
| Data Source  | HTTP request, DioException ushlash  | `ApiResult`  |
| Repository   | Status code bo'yicha qaror qabul    | `Failure`    |
| UI           | User-friendly message ko'rsatish    | Widget/Text  |

---

## 🎯 MAQSAD

✅ Clean Architecture prinsiplari  
✅ Test yozish oson  
✅ Scalable structure  
✅ Senior-level kod sifati  

---

## 📞 QANDAY ISHLATISH

1. `ApiResult` dan foydalaning (Data Source)
2. `Failure` qaytaring (Repository)
3. User message ko'rsating (UI)

**ESLATMA:** Har bir layer o'z mas'uliyatini bajarishi kerak!
