import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

/// Concrete implementation of [ProductRepository] backed by Beeceptor REST API.
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({required ProductRemoteDataSource remoteDataSource})
      : this._(remoteDataSource);

  ProductRepositoryImpl._(this._remoteDataSource);

  final ProductRemoteDataSource _remoteDataSource;

  @override
  Future<List<ProductEntity>> getProducts() => _remoteDataSource.getProducts();

  @override
  Future<ProductEntity> getProductById(String id) =>
      _remoteDataSource.getProductById(id);

  @override
  Future<ProductEntity> createProduct(CreateProductParams params) =>
      _remoteDataSource.createProduct(params);

  @override
  Future<ProductEntity> updateProduct(ProductEntity product) =>
      _remoteDataSource.updateProduct(ProductModel.fromEntity(product));

  @override
  Future<ProductEntity> patchStockQuantity({
    required String id,
    required int stockQuantity,
  }) =>
      _remoteDataSource.patchStockQuantity(
        id: id,
        stockQuantity: stockQuantity,
      );

  @override
  Future<void> deleteProduct(String id) => _remoteDataSource.deleteProduct(id);
}
