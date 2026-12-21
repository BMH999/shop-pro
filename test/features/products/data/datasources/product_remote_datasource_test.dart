import 'package:crud_api_integration/core/error/api_exception.dart';
import 'package:crud_api_integration/features/products/data/datasources/product_remote_datasource.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const input = ProductInput(
    name: 'Lamp',
    sku: 'L1',
    unitPrice: 11.5,
    stockQuantity: 4,
  );
  late ProductApi api;
  late Object? body;
  late int status;
  setUp(() {
    status = 200;
    body = null;
    final dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (o, handler) {
            final response = Response<dynamic>(
              requestOptions: o,
              statusCode: status,
              data: body,
            );
            if (status >= 400) {
              handler.reject(
                DioException(
                  requestOptions: o,
                  response: response,
                  type: DioExceptionType.badResponse,
                ),
              );
            } else {
              handler.resolve(response);
            }
          },
        ),
      );
    api = ProductApi(dio);
  });
  test('malformed collection is an error, not an empty catalog', () async {
    body = {'products': 'invalid'};
    await expectLater(api.getProducts(), throwsA(isA<ApiException>()));
    body = {'products': []};
    expect(await api.getProducts(), isEmpty);
  });
  test('create merges fields when the server returns only an ID', () async {
    body = {'id': 195};
    expect((await api.createProduct(input)).fields, input);
  });
  test('unexpected update IDs cannot replace another product', () async {
    body = {'id': 4};
    await expectLater(
      api.updateProduct(const ProductEntity(id: '3', fields: input)),
      throwsA(isA<ApiException>()),
    );
  });
  test('delete requires an explicit matching confirmation', () async {
    body = {'id': 2, 'isDeleted': false};
    await expectLater(api.deleteProduct('2'), throwsA(isA<ApiException>()));
  });
  test('rate limiting is reported in user-facing feedback', () async {
    status = 429;
    await expectLater(
      api.getProducts(),
      throwsA(
        isA<ApiException>().having(
          (e) => e.message,
          'message',
          contains('Too many'),
        ),
      ),
    );
  });
}
