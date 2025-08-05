import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';
import '../network/network_info.dart';
import '../network/network_info_impl.dart';
import '../../features/product/data/datasources/product_local_data_source.dart';
import '../../features/product/data/datasources/product_local_data_source_impl.dart';
import '../../features/product/data/datasources/product_remote_data_source.dart';
import '../../features/product/data/datasources/product_remote_data_source_impl.dart';
import '../../features/product/data/repositories/product_repository_impl.dart';
import '../../features/product/domain/repositories/product_repository.dart';
import '../../features/product/domain/usecases/create_product.dart';
import '../../features/product/domain/usecases/delete_product.dart';
import '../../features/product/domain/usecases/update_product.dart';
import '../../features/product/domain/usecases/view_all_products.dart';
import '../../features/product/domain/usecases/view_product.dart';

// Create a global instance of GetIt.
// 'sl' is a common abbreviation for Service Locator.
final sl = GetIt.instance;

// We will call this function from main.dart to initialize all dependencies
Future<void> init() async {
  // ===== Core =====
  // Registering ApiClient as a lazy singleton. It will be created only when it's first needed.
  sl.registerLazySingleton(() => ApiClient(client: sl()));
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  // Registering external packages as lazy singletons
  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => InternetConnectionChecker.instance);

  // For SharedPreferences, we need an instance, so we can't register it lazily.
  // We await the instance and then register it as a singleton.
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerSingleton<SharedPreferences>(sharedPreferences);

  // ===== Features - Product =====

  // --- Data Sources ---
  // Registering data sources as lazy singletons.
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(apiClient: sl()),
  );
  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(sharedPreferences: sl()),
  );

  // --- Repository ---
  // Registering the repository implementation as a lazy singleton.
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // --- Use Cases ---
  // Use cases are typically registered as factories, because they are simple,
  // lightweight classes that don't hold any state. A new instance is created
  // every time one is requested.
  sl.registerFactory(() => ViewAllProductsUseCase(sl()));
  sl.registerFactory(() => ViewProductUseCase(sl()));
  sl.registerFactory(() => CreateProductUseCase(sl()));
  sl.registerFactory(() => UpdateProductUseCase(sl()));
  sl.registerFactory(() => DeleteProductUseCase(sl()));
}
