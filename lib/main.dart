import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/network/network_info.dart';
import 'core/network/network_info_impl.dart';
import 'features/product/data/datasources/product_local_data_source.dart';
import 'features/product/data/datasources/product_local_data_source_impl.dart';
import 'features/product/data/datasources/product_remote_data_source.dart';
import 'features/product/data/datasources/product_remote_data_source_impl.dart';
import 'features/product/data/repositories/product_repository_impl.dart';
import 'features/product/domain/repositories/product_repository.dart';
import 'features/product/domain/usecases/create_product.dart';
import 'features/product/domain/usecases/delete_product.dart';
import 'features/product/domain/usecases/update_product.dart';
import 'features/product/domain/usecases/view_all_products.dart';
import 'features/product/domain/usecases/view_product.dart';

// THIS IS THE FINAL, CORRECT IMPORT PATH
import 'features/product/presentation/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ===== DEPENDENCY INJECTION (RESTORED TO WORKING STATE) =====

  final sharedPreferences = await SharedPreferences.getInstance();
  // Correctly instantiating NetworkInfoImpl to match the code in Step 1
  final networkInfo = NetworkInfoImpl(InternetConnectionChecker());
  final apiClient = ApiClient(client: http.Client());

  final productRemoteDataSource =
      ProductRemoteDataSourceImpl(apiClient: apiClient);
  final productLocalDataSource =
      ProductLocalDataSourceImpl(sharedPreferences: sharedPreferences);
  final productRepository = ProductRepositoryImpl(
    remoteDataSource: productRemoteDataSource,
    localDataSource: productLocalDataSource,
    networkInfo: networkInfo,
  );

  final viewAllProductsUseCase = ViewAllProductsUseCase(productRepository);
  final viewProductUseCase = ViewProductUseCase(productRepository);
  final createProductUseCase = CreateProductUseCase(productRepository);
  final updateProductUseCase = UpdateProductUseCase(productRepository);
  final deleteProductUseCase = DeleteProductUseCase(productRepository);

  runApp(
    MyApp(
      viewAllProductsUseCase: viewAllProductsUseCase,
      viewProductUseCase: viewProductUseCase,
      createProductUseCase: createProductUseCase,
      updateProductUseCase: updateProductUseCase,
      deleteProductUseCase: deleteProductUseCase,
    ),
  );
}

class MyApp extends StatelessWidget {
  final ViewAllProductsUseCase viewAllProductsUseCase;
  final ViewProductUseCase viewProductUseCase;
  final CreateProductUseCase createProductUseCase;
  final UpdateProductUseCase updateProductUseCase;
  final DeleteProductUseCase deleteProductUseCase;

  const MyApp({
    super.key,
    required this.viewAllProductsUseCase,
    required this.viewProductUseCase,
    required this.createProductUseCase,
    required this.updateProductUseCase,
    required this.deleteProductUseCase,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'eCommerce App',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[50],
        fontFamily: 'Poppins',
      ),
      debugShowCheckedModeBanner: false,
      home: HomeScreen(
        // This will now be found correctly
        viewAllProductsUseCase: viewAllProductsUseCase,
        viewProductUseCase: viewProductUseCase,
        createProductUseCase: createProductUseCase,
        updateProductUseCase: updateProductUseCase,
        deleteProductUseCase: deleteProductUseCase,
      ),
    );
  }
}
