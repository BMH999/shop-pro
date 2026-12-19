import '../../../../core/config/api_config.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_demo_datasource.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

/// Repository routing CRUD operations to either Beeceptor Live REST API
/// or the interactive in-memory Demo DataSource based on [ApiConfig.mode].
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required ProductRemoteDataSource remoteDataSource,
    required ProductDemoDataSource demoDataSource,
    required ApiConfig apiConfig,
  }) : this._(remoteDataSource, demoDataSource, apiConfig);

  ProductRepositoryImpl._(
    this._remoteDataSource,
    this._demoDataSource,
    this._apiConfig,
  );

  final ProductRemoteDataSource _remoteDataSource;
  final ProductDemoDataSource _demoDataSource;
  final ApiConfig _apiConfig;

  bool get _useDemo => _apiConfig.isDemoMode;

  @override
  Future<List<ProductEntity>> getProducts() => _useDemo
      ? _demoDataSource.getProducts()
      : _remoteDataSource.getProducts();

  @override
  Future<List<ProductEntity>> searchProducts(String query) => _useDemo
      ? _demoDataSource.searchProducts(query)
      : _remoteDataSource.searchProducts(query);

  @override
  Future<ProductEntity> getProductById(String id) => _useDemo
      ? _demoDataSource.getProductById(id)
      : _remoteDataSource.getProductById(id);

  @override
  Future<ProductEntity> createProduct(CreateProductParams params) => _useDemo
      ? _demoDataSource.createProduct(params)
      : _remoteDataSource.createProduct(params);

  @override
  Future<ProductEntity> updateProduct(ProductEntity product) {
    final model = ProductModel.fromEntity(product);
    return _useDemo
        ? _demoDataSource.updateProduct(model)
        : _remoteDataSource.updateProduct(model);
  }

  @override
  Future<ProductEntity> patchStockQuantity({
    required String id,
    required int stockQuantity,
  }) =>
      _useDemo
          ? _demoDataSource.patchStockQuantity(
              id: id,
              stockQuantity: stockQuantity,
            )
          : _remoteDataSource.patchStockQuantity(
              id: id,
              stockQuantity: stockQuantity,
            );

  @override
  Future<void> deleteProduct(String id) => _useDemo
      ? _demoDataSource.deleteProduct(id)
      : _remoteDataSource.deleteProduct(id);

  @override
  Future<void> resetDemoData() async {
    _demoDataSource.reset();
  }
}
