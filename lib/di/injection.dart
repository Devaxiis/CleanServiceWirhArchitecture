import 'package:get_it/get_it.dart';
import 'package:new_api_service/core/network/dio_client.dart';
import 'package:new_api_service/data/data_sources/remote_data_sources.dart';
import 'package:new_api_service/data/data_sources/remote_data_sources_impl.dart';
import 'package:new_api_service/data/repositories/repositories_impl.dart';
import 'package:new_api_service/domain/repositories/repositories.dart';

/// GetIt singleton instance
final di = GetIt.instance;

/// Initialize all dependencies
Future<void> initializeDependencies() async {
  // Core - Network
  di.registerLazySingleton<DioClient>(() => DioClient());

  // Data Sources
  di.registerLazySingleton<RemoteDataSource>(
    () => RemoteDataSourceImpl(dio: di<DioClient>().dio),
  );

  // Repositories
  di.registerLazySingleton<Repository>(
    () => RepositoryImpl(remoteDataSource: di()),
  );

  // Use Cases
  // di.registerLazySingleton(() => GetUserUseCase(di()));
  
  // Blocs/Cubits
  // di.registerFactory(() => UserBloc(di()));
}
