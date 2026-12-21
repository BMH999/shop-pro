import 'package:dio/dio.dart';

import '../../../../core/error/api_exception.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

class ProductApi implements ProductRepository {
  ProductApi(this._dio);
  final Dio _dio;
  static const _url = 'https://dummyjson.com/products';

  Future<T> _request<T>(Future<T> Function() send) async {
    try {
      return await send();
    } on DioException catch (error) {
      final message = switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.transformTimeout => 'Request timed out. Please retry.',
        DioExceptionType.connectionError =>
          'Check your internet connection and retry.',
        _ => switch (error.response?.statusCode) {
          404 => 'Product not found. Refresh the list.',
          429 => 'Too many requests. Wait a moment and retry.',
          400 || 422 => 'Check the product fields and try again.',
          _ => 'Could not complete the request. Please retry.',
        },
      };
      throw ApiException(message);
    } on FormatException {
      throw const ApiException('Unexpected product data. Please retry.');
    }
  }

  @override
  Future<List<ProductEntity>> getProducts() => _request(() async {
    final response = await _dio.get<dynamic>(
      _url,
      queryParameters: {'limit': 0},
    );
    if (response.data case {'products': List items}) {
      return items.map(decodeProduct).toList(growable: false);
    }
    throw const FormatException();
  });

  @override
  Future<ProductEntity> createProduct(ProductInput input) => _request(() async {
    final payload = productPayload(input);
    final result = await _dio.post<dynamic>('$_url/add', data: payload);
    if (result.data case final Map<String, dynamic> data) {
      return decodeProduct({...payload, ...data});
    }
    throw const FormatException();
  });

  @override
  Future<ProductEntity> updateProduct(ProductEntity product) =>
      _request(() async {
        final payload = productPayload(product.fields);
        final result = await _dio.put<dynamic>(
          '$_url/${product.id}',
          data: payload,
        );
        if (result.data case final Map<String, dynamic> data
            when data['id'].toString() == product.id) {
          return decodeProduct({
            ...payload,
            'thumbnail': product.thumbnailUrl,
            ...data,
          });
        }
        throw const FormatException();
      });

  @override
  Future<void> deleteProduct(String id) => _request(() async {
    final result = await _dio.delete<dynamic>('$_url/$id');
    if (result.data case {'id': int deleted, 'isDeleted': true}
        when deleted.toString() == id) {
      return;
    }
    throw const FormatException();
  });
}
