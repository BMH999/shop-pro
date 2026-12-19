import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/products/data/datasources/product_demo_datasource.dart';
import '../../features/products/data/datasources/product_local_cache_datasource.dart';
import '../../features/products/data/datasources/product_remote_datasource.dart';
import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/presentation/bloc/product_bloc.dart';
import '../config/api_config.dart';
import '../network/dio_client.dart';
import '../theme/theme_cubit.dart';

final sl = GetIt.instance;

/// Registers all core services, datasources, repositories, and BLoCs.
Future<void> initServiceLocator() async {
  // Core
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<ApiConfig>(() => ApiConfig(sl()));
  sl.registerLazySingleton<ThemeCubit>(() => ThemeCubit(sl()));
  sl.registerLazySingleton<DioClient>(() => DioClient());
  sl.registerLazySingleton<Dio>(() => sl<DioClient>().dio);

  // Products Feature — Data
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(
      dio: sl(),
      apiConfig: sl(),
    ),
  );
  sl.registerLazySingleton<ProductDemoDataSource>(
    () => ProductDemoDataSource(),
  );
  sl.registerLazySingleton<ProductLocalCacheDataSource>(
    () => ProductLocalCacheDataSource(sl()),
  );
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: sl(),
      demoDataSource: sl(),
      localCache: sl(),
      apiConfig: sl(),
    ),
  );

  // Products Feature — Presentation
  sl.registerFactory<ProductBloc>(
    () => ProductBloc(
      repository: sl(),
      apiConfig: sl(),
    ),
  );
}
