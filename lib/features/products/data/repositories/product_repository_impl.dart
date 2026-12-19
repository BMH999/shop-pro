import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/sale_invoice.dart';
import '../../domain/entities/stock_activity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_demo_datasource.dart';
import '../datasources/product_local_cache_datasource.dart';
import '../datasources/product_remote_datasource.dart';
import '../models/product_model.dart';

/// Offline-first repository routing CRUD operations to Live REST API
/// (DummyJSON / Beeceptor) with automatic local cache fallback on network
/// outages, or to the in-memory Offline Demo datasource.
class ProductRepositoryImpl implements ProductRepository {
  ProductRepositoryImpl({
    required ProductRemoteDataSource remoteDataSource,
    required ProductDemoDataSource demoDataSource,
    required ProductLocalCacheDataSource localCache,
    required ApiConfig apiConfig,
  }) : this._(remoteDataSource, demoDataSource, localCache, apiConfig);

  ProductRepositoryImpl._(
    this._remoteDataSource,
    this._demoDataSource,
    this._localCache,
    this._apiConfig,
  );

  final ProductRemoteDataSource _remoteDataSource;
  final ProductDemoDataSource _demoDataSource;
  final ProductLocalCacheDataSource _localCache;
  final ApiConfig _apiConfig;

  bool _lastFetchUsedCache = false;

  @override
  bool get lastFetchUsedCache => _lastFetchUsedCache;

  bool get _useDemo => _apiConfig.isDemoMode;

  @override
  Future<List<ProductEntity>> getProducts() async {
    if (_useDemo) {
      _lastFetchUsedCache = false;
      return _demoDataSource.getProducts();
    }

    try {
      final remote = await _remoteDataSource.getProducts();
      _lastFetchUsedCache = false;
      await _localCache.cacheProducts(remote);
      return remote;
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.network || e.type == ApiErrorType.timeout) {
        final cached = _localCache.getCachedProducts();
        if (cached.isNotEmpty) {
          _lastFetchUsedCache = true;
          return cached;
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<ProductEntity>> searchProducts(String query) async {
    if (_useDemo) {
      return _demoDataSource.searchProducts(query);
    }
    try {
      return await _remoteDataSource.searchProducts(query);
    } on ApiException catch (e) {
      if (e.type == ApiErrorType.network || e.type == ApiErrorType.timeout) {
        final lower = query.trim().toLowerCase();
        return _localCache
            .getCachedProducts()
            .where(
              (p) =>
                  p.name.toLowerCase().contains(lower) ||
                  p.sku.toLowerCase().contains(lower) ||
                  p.supplier.toLowerCase().contains(lower),
            )
            .toList();
      }
      rethrow;
    }
  }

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

  @override
  List<StockActivity> getActivities() => _localCache.getActivities();

  @override
  Future<void> saveActivities(List<StockActivity> activities) =>
      _localCache.saveActivities(activities);

  @override
  List<SaleInvoice> getInvoices() => _localCache.getInvoices();

  @override
  Future<void> saveInvoices(List<SaleInvoice> invoices) =>
      _localCache.saveInvoices(invoices);
}
