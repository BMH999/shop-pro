import 'package:crud_api_integration/core/config/api_config.dart';
import 'package:crud_api_integration/core/error/api_exception.dart';
import 'package:crud_api_integration/features/products/data/datasources/product_remote_datasource.dart';
import 'package:crud_api_integration/features/products/data/models/product_model.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:crud_api_integration/features/products/domain/repositories/product_repository.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

class MockApiConfig extends Mock implements ApiConfig {}

void main() {
  late MockDio mockDio;
  late MockApiConfig mockApiConfig;
  late ProductRemoteDataSourceImpl dataSource;

  const baseUrl = 'https://shoppro.free.beeceptor.com/api/products';

  setUp(() {
    mockDio = MockDio();
    mockApiConfig = MockApiConfig();
    when(() => mockApiConfig.endpointUrl).thenReturn(baseUrl);
    when(() => mockApiConfig.isDummyJson).thenReturn(false);
    dataSource = ProductRemoteDataSourceImpl(
      dio: mockDio,
      apiConfig: mockApiConfig,
    );
  });

  group('ProductRemoteDataSourceImpl', () {
    test('getProducts parses JSON list from GET collection URL', () async {
      when(() => mockDio.get<dynamic>(baseUrl)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: baseUrl),
          statusCode: 200,
          data: [
            {
              'id': 'p1',
              'sku': 'BEV-101',
              'name': 'Espresso Beans',
              'category': 'beverages',
              'unitPrice': 24.5,
              'costPrice': 14.0,
              'stockQuantity': 30,
            },
          ],
        ),
      );

      final result = await dataSource.getProducts();

      expect(result, hasLength(1));
      expect(result.first.sku, 'BEV-101');
      expect(result.first.stockQuantity, 30);
    });

    test('throws endpointNotConfigured when Beeceptor returns setup text',
        () async {
      when(() => mockDio.get<dynamic>(baseUrl)).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: baseUrl),
          statusCode: 200,
          data:
              'Hey ya! Great to see you here. BTW, nothing is configured here. Create a mock server on Beeceptor.com',
        ),
      );

      expect(
        () => dataSource.getProducts(),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiErrorType.endpointNotConfigured,
          ),
        ),
      );
    });

    test('createProduct posts payload and returns created item with id',
        () async {
      when(() => mockDio.post<dynamic>(baseUrl, data: any(named: 'data')))
          .thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: baseUrl),
          statusCode: 201,
          data: {
            'id': 'gen-1',
            'sku': 'POS-100',
            'name': 'Receipt Printer',
            'category': 'electronics',
            'unitPrice': 120.0,
            'costPrice': 80.0,
            'stockQuantity': 5,
          },
        ),
      );

      final created = await dataSource.createProduct(
        const CreateProductParams(
          sku: 'POS-100',
          name: 'Receipt Printer',
          category: ProductCategory.electronics,
          unitPrice: 120.0,
          costPrice: 80.0,
          stockQuantity: 5,
        ),
      );

      expect(created.id, 'gen-1');
      expect(created.name, 'Receipt Printer');
    });

    test('patchStockQuantity sends PATCH to item URL', () async {
      when(
        () => mockDio.patch<dynamic>('$baseUrl/p1', data: any(named: 'data')),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '$baseUrl/p1'),
          statusCode: 200,
          data: {
            'id': 'p1',
            'sku': 'BEV-101',
            'name': 'Espresso Beans',
            'category': 'beverages',
            'unitPrice': 24.5,
            'costPrice': 14.0,
            'stockQuantity': 31,
          },
        ),
      );

      final patched = await dataSource.patchStockQuantity(
        id: 'p1',
        stockQuantity: 31,
      );
      expect(patched.stockQuantity, 31);
    });

    test('updateProduct sends PUT and deleteProduct maps 429 rate limits',
        () async {
      const product = ProductModel(
        id: 'p1',
        sku: 'BEV-101',
        name: 'Updated Beans',
        category: ProductCategory.beverages,
        unitPrice: 26.0,
        costPrice: 14.0,
        stockQuantity: 25,
      );

      when(
        () => mockDio.put<dynamic>('$baseUrl/p1', data: any(named: 'data')),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '$baseUrl/p1'),
          statusCode: 200,
          data: {
            'id': 'p1',
            'sku': 'BEV-101',
            'name': 'Updated Beans',
            'category': 'beverages',
            'unitPrice': 26.0,
            'costPrice': 14.0,
            'stockQuantity': 25,
          },
        ),
      );

      final updated = await dataSource.updateProduct(product);
      expect(updated.unitPrice, 26.0);

      when(() => mockDio.delete<dynamic>('$baseUrl/p1')).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '$baseUrl/p1'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '$baseUrl/p1'),
            statusCode: 429,
            data: 'Rate limit exceeded',
          ),
        ),
      );

      expect(
        () => dataSource.deleteProduct('p1'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.type,
            'type',
            ApiErrorType.rateLimited,
          ),
        ),
      );
    });

    test('supports DummyJSON wrapped products response and /search endpoint',
        () async {
      const dummyBase = 'https://dummyjson.com/products';
      when(() => mockApiConfig.endpointUrl).thenReturn(dummyBase);
      when(() => mockApiConfig.isDummyJson).thenReturn(true);

      when(() => mockDio.get<dynamic>('$dummyBase?limit=30')).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '$dummyBase?limit=30'),
          statusCode: 200,
          data: {
            'products': [
              {
                'id': 1,
                'title': 'Essence Mascara',
                'sku': 'BEA-001',
                'category': 'beauty',
                'price': 9.99,
                'stock': 45,
                'brand': 'Essence',
                'thumbnail': 'https://cdn.dummyjson.com/thumb.webp',
              },
            ],
            'total': 1,
          },
        ),
      );

      final items = await dataSource.getProducts();
      expect(items, hasLength(1));
      expect(items.first.name, 'Essence Mascara');
      expect(items.first.thumbnailUrl, 'https://cdn.dummyjson.com/thumb.webp');

      when(
        () => mockDio.get<dynamic>(
          '$dummyBase/search',
          queryParameters: {'q': 'mascara', 'limit': 30},
        ),
      ).thenAnswer(
        (_) async => Response(
          requestOptions: RequestOptions(path: '$dummyBase/search'),
          statusCode: 200,
          data: {
            'products': [
              {
                'id': 1,
                'title': 'Essence Mascara',
                'sku': 'BEA-001',
                'category': 'beauty',
                'price': 9.99,
                'stock': 45,
              },
            ],
          },
        ),
      );

      final searched = await dataSource.searchProducts('mascara');
      expect(searched, hasLength(1));
    });
  });
}
