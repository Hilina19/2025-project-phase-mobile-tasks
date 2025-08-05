import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:ecommerce_app/core/api/api_client.dart';
import 'package:ecommerce_app/core/error/exceptions.dart';
import 'package:ecommerce_app/features/product/data/datasources/product_remote_data_source_impl.dart';
import 'package:ecommerce_app/features/product/data/models/product_model.dart';

import 'product_remote_data_source_test.mocks.dart';

@GenerateMocks([ApiClient])
void main() {
  late ProductRemoteDataSourceImpl dataSource;
  late MockApiClient mockApiClient;

  setUp(() {
    mockApiClient = MockApiClient();
    dataSource = ProductRemoteDataSourceImpl(apiClient: mockApiClient);
  });

  Map<String, dynamic> productListFixture() {
    return {
      'products': [
        {
          "id": "1",
          "name": "iPhone 9",
          "description": "An apple mobile which is nothing like apple",
          "price": 549.0,
          "imageUrl": "url1"
        }
      ]
    };
  }

  final tProductModel =
      ProductModel.fromJson(productListFixture()['products']![0]);

  group('getAllProducts', () {
    const tEndpoint = '/products'; // Define the expected endpoint

    test(
      'should call apiClient.get with the correct endpoint',
      () async {
        // arrange
        // THE FIX: Replace any() with the specific endpoint string
        when(mockApiClient.get(tEndpoint))
            .thenAnswer((_) async => productListFixture());
        // act
        await dataSource.getAllProducts();
        // assert
        verify(mockApiClient.get(tEndpoint));
        verifyNoMoreInteractions(mockApiClient);
      },
    );

    test(
      'should return List<ProductModel> when the call is successful',
      () async {
        // arrange
        // THE FIX: Replace any() with the specific endpoint string
        when(mockApiClient.get(tEndpoint))
            .thenAnswer((_) async => productListFixture());
        // act
        final result = await dataSource.getAllProducts();
        // assert
        expect(result, equals([tProductModel]));
      },
    );

    test(
      'should throw a ServerException when the call is unsuccessful',
      () async {
        // arrange
        // THE FIX: Replace any() with the specific endpoint string
        when(mockApiClient.get(tEndpoint)).thenThrow(ServerException());
        // act
        final call = dataSource.getAllProducts;
        // assert
        expect(() => call(), throwsA(isA<ServerException>()));
      },
    );
  });
}
