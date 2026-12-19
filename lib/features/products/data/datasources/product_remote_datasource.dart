import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../../../core/network/dio_client.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

/// Remote datasource communicating directly with Beeceptor's Free CRUD API.
abstract interface class ProductRemoteDataSource {
  Future<List<ProductModel>> getProducts();
  Future<ProductModel> getProductById(String id);
  Future<ProductModel> createProduct(CreateProductParams params);
  Future<ProductModel> updateProduct(ProductModel product);
  Future<ProductModel> patchStockQuantity({
    required String id,
    required int stockQuantity,
  });
  Future<void> deleteProduct(String id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  ProductRemoteDataSourceImpl({
    required Dio dio,
    required ApiConfig apiConfig,
  }) : this._(dio, apiConfig);

  ProductRemoteDataSourceImpl._(this._dio, this._apiConfig);

  final Dio _dio;
  final ApiConfig _apiConfig;

  String get _collectionUrl => _apiConfig.endpointUrl;
  String _itemUrl(String id) => '$_collectionUrl/${Uri.encodeComponent(id)}';

  @override
  Future<List<ProductModel>> getProducts() async {
    try {
      final response = await _dio.get<dynamic>(_collectionUrl);
      final parsed = _normalizeResponseData(response.data);

      if (parsed == null) return const [];

      if (parsed is List) {
        return parsed
            .whereType<Map<dynamic, dynamic>>()
            .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      if (parsed is Map && parsed['data'] is List) {
        return (parsed['data'] as List)
            .whereType<Map<dynamic, dynamic>>()
            .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }

      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Unexpected response format from server.',
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<ProductModel> getProductById(String id) async {
    try {
      final response = await _dio.get<dynamic>(_itemUrl(id));
      final parsed = _normalizeResponseData(response.data);
      if (parsed is Map<dynamic, dynamic>) {
        return ProductModel.fromJson(Map<String, dynamic>.from(parsed));
      }
      throw const ApiException(
        type: ApiErrorType.notFound,
        message: 'Product details could not be parsed.',
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<ProductModel> createProduct(CreateProductParams params) async {
    try {
      final payload = ProductModel.toCreateJson(
        sku: params.sku,
        name: params.name,
        category: params.category,
        unitPrice: params.unitPrice,
        costPrice: params.costPrice,
        stockQuantity: params.stockQuantity,
        lowStockThreshold: params.lowStockThreshold,
        supplier: params.supplier,
        description: params.description,
      );
      final response = await _dio.post<dynamic>(_collectionUrl, data: payload);
      final parsed = _normalizeResponseData(response.data);

      if (parsed is Map<dynamic, dynamic>) {
        return ProductModel.fromJson(Map<String, dynamic>.from(parsed));
      }

      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Server did not return the created product.',
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<ProductModel> updateProduct(ProductModel product) async {
    try {
      final payload = product.toUpdateJson();
      final response =
          await _dio.put<dynamic>(_itemUrl(product.id), data: payload);
      final parsed = _normalizeResponseData(response.data);

      if (parsed is Map<dynamic, dynamic>) {
        return ProductModel.fromJson(Map<String, dynamic>.from(parsed));
      }
      return product;
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<ProductModel> patchStockQuantity({
    required String id,
    required int stockQuantity,
  }) async {
    try {
      final payload = ProductModel.toPatchStockJson(stockQuantity);
      final response = await _dio.patch<dynamic>(_itemUrl(id), data: payload);
      final parsed = _normalizeResponseData(response.data);

      if (parsed is Map<dynamic, dynamic>) {
        return ProductModel.fromJson(Map<String, dynamic>.from(parsed));
      }

      throw const ApiException(
        type: ApiErrorType.unknown,
        message: 'Server did not return the updated product.',
      );
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  @override
  Future<void> deleteProduct(String id) async {
    try {
      final response = await _dio.delete<dynamic>(_itemUrl(id));
      _normalizeResponseData(response.data);
    } on DioException catch (e) {
      throw DioClient.mapDioException(e);
    }
  }

  /// Decodes raw JSON strings if needed and detects Beeceptor's unconfigured message.
  dynamic _normalizeResponseData(dynamic data) {
    if (data == null) return null;

    if (data is String) {
      final trimmed = data.trim();
      if (trimmed.isEmpty) return null;

      if (trimmed.toLowerCase().contains('nothing is configured here') ||
          trimmed.toLowerCase().contains('create a mock server on beeceptor')) {
        throw const ApiException(
          type: ApiErrorType.endpointNotConfigured,
          message:
              'This Beeceptor endpoint is not configured yet. Create a free CRUD API at beeceptor.com/crud-api (e.g. /api/products) and paste the URL in API Settings.',
        );
      }

      try {
        return jsonDecode(trimmed);
      } catch (_) {
        return trimmed;
      }
    }

    return data;
  }
}
