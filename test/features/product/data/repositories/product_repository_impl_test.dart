import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
// These imports are placeholders for when we write the real test
import 'package:ecommerce_app/core/network/network_info.dart';
import 'package:ecommerce_app/features/product/data/datasources/product_local_data_source.dart';
import 'package:ecommerce_app/features/product/data/datasources/product_remote_data_source.dart';

// This annotation will generate the mock file correctly now
@GenerateMocks([ProductRemoteDataSource, ProductLocalDataSource, NetworkInfo])
void main() {
  // We will add the actual tests here later.
  // This file is now clean and will not cause build errors.
}
