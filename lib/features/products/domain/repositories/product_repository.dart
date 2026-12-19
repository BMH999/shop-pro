import '../entities/product_entity.dart';
import '../entities/sale_invoice.dart';
import '../entities/stock_activity.dart';

/// Input payload for creating a new product record.
class CreateProductParams {
  const CreateProductParams({
    required this.sku,
    required this.name,
    required this.category,
    required this.unitPrice,
    required this.costPrice,
    required this.stockQuantity,
    this.lowStockThreshold = 10,
    this.supplier = '',
    this.description = '',
  });

  final String sku;
  final String name;
  final ProductCategory category;
  final double unitPrice;
  final double costPrice;
  final int stockQuantity;
  final int lowStockThreshold;
  final String supplier;
  final String description;
}

/// Abstract repository contract decoupling domain/BLoC from data sources.
abstract interface class ProductRepository {
  Future<List<ProductEntity>> getProducts();

  Future<List<ProductEntity>> searchProducts(String query);

  Future<ProductEntity> getProductById(String id);

  Future<ProductEntity> createProduct(CreateProductParams params);

  Future<ProductEntity> updateProduct(ProductEntity product);

  Future<ProductEntity> patchStockQuantity({
    required String id,
    required int stockQuantity,
  });

  Future<void> deleteProduct(String id);

  Future<void> resetDemoData();

  bool get lastFetchUsedCache;

  List<StockActivity> getActivities();

  Future<void> saveActivities(List<StockActivity> activities);

  List<SaleInvoice> getInvoices();

  Future<void> saveInvoices(List<SaleInvoice> invoices);
}
