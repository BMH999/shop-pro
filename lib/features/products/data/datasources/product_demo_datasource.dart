import '../../../../core/error/api_exception.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

/// In-memory stateful dummy datasource for instant offline/demo evaluation.
///
/// Mirrors Beeceptor's full REST CRUD semantics (auto-generated IDs, PUT,
/// PATCH, DELETE) with curated SME Retail & POS inventory records.
class ProductDemoDataSource {
  ProductDemoDataSource() : _items = _buildInitialSeed();

  final List<ProductModel> _items;
  int _nextId = 1009;

  Future<List<ProductModel>> getProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return List<ProductModel>.unmodifiable(_items);
  }

  Future<ProductModel> getProductById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) {
      throw const ApiException(
        type: ApiErrorType.notFound,
        message: 'Product not found in demo inventory.',
      );
    }
    return _items[index];
  }

  Future<ProductModel> createProduct(CreateProductParams params) async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    final now = DateTime.now().toUtc();
    final created = ProductModel(
      id: 'demo-${_nextId++}',
      sku: params.sku.trim().toUpperCase(),
      name: params.name.trim(),
      category: params.category,
      unitPrice: params.unitPrice,
      costPrice: params.costPrice,
      stockQuantity: params.stockQuantity,
      lowStockThreshold: params.lowStockThreshold,
      supplier: params.supplier.trim(),
      description: params.description.trim(),
      createdAt: now,
      updatedAt: now,
    );
    _items.insert(0, created);
    return created;
  }

  Future<ProductModel> updateProduct(ProductModel product) async {
    await Future<void>.delayed(const Duration(milliseconds: 180));
    final index = _items.indexWhere((e) => e.id == product.id);
    if (index == -1) {
      throw const ApiException(
        type: ApiErrorType.notFound,
        message: 'Product not found in demo inventory.',
      );
    }
    final updated = ProductModel.fromEntity(
      product.copyWith(updatedAt: DateTime.now().toUtc()),
    );
    _items[index] = updated;
    return updated;
  }

  Future<ProductModel> patchStockQuantity({
    required String id,
    required int stockQuantity,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 140));
    final index = _items.indexWhere((e) => e.id == id);
    if (index == -1) {
      throw const ApiException(
        type: ApiErrorType.notFound,
        message: 'Product not found in demo inventory.',
      );
    }
    final updated = ProductModel.fromEntity(
      _items[index].copyWith(
        stockQuantity: stockQuantity,
        updatedAt: DateTime.now().toUtc(),
      ),
    );
    _items[index] = updated;
    return updated;
  }

  Future<void> deleteProduct(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 150));
    _items.removeWhere((e) => e.id == id);
  }

  /// Restores the default curated SME/POS dummy dataset.
  void reset() {
    _items
      ..clear()
      ..addAll(_buildInitialSeed());
  }

  static List<ProductModel> _buildInitialSeed() {
    final now = DateTime.now().toUtc();
    return [
      ProductModel(
        id: 'demo-1001',
        sku: 'BEV-1001',
        name: 'Arabica Espresso Beans (1kg)',
        category: ProductCategory.beverages,
        unitPrice: 24.50,
        costPrice: 13.80,
        stockQuantity: 42,
        lowStockThreshold: 12,
        supplier: 'Highland Roasters Co.',
        description:
            'Single-origin medium-dark roast whole beans tailored for café & restaurant espresso bars. Sealed with one-way aroma valve.',
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      ProductModel(
        id: 'demo-1002',
        sku: 'POS-2040',
        name: 'Thermal Receipt Paper Rolls (80mm)',
        category: ProductCategory.supplies,
        unitPrice: 14.00,
        costPrice: 7.20,
        stockQuantity: 6,
        lowStockThreshold: 10,
        supplier: 'Metro Retail Supplies',
        description:
            'Pack of 10 BPA-free high-contrast thermal rolls compatible with standard 80mm POS receipt printers.',
        createdAt: now.subtract(const Duration(days: 9)),
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
      ProductModel(
        id: 'demo-1003',
        sku: 'ELC-3099',
        name: 'Wireless 2D QR & Barcode Scanner',
        category: ProductCategory.electronics,
        unitPrice: 68.00,
        costPrice: 41.50,
        stockQuantity: 0,
        lowStockThreshold: 5,
        supplier: 'Ophir Hardware Partners',
        description:
            'Bluetooth + 2.4GHz handheld scanner supporting 1D/2D barcodes and mobile payment QR codes with charging cradle.',
        createdAt: now.subtract(const Duration(days: 18)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      ProductModel(
        id: 'demo-1004',
        sku: 'GRC-4120',
        name: 'Organic Oat Milk Barista Edition (1L)',
        category: ProductCategory.groceries,
        unitPrice: 4.80,
        costPrice: 2.75,
        stockQuantity: 9,
        lowStockThreshold: 15,
        supplier: 'GreenValley Distributors',
        description:
            'Creamy micro-foam plant-based milk formulated for specialty coffee drinks. Shelf-stable UHT carton.',
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(hours: 8)),
      ),
      ProductModel(
        id: 'demo-1005',
        sku: 'APP-5012',
        name: 'Canvas Barista Apron (Navy)',
        category: ProductCategory.apparel,
        unitPrice: 29.00,
        costPrice: 14.50,
        stockQuantity: 24,
        lowStockThreshold: 8,
        supplier: 'Yangon Textile Studio',
        description:
            'Water-resistant heavy cotton canvas apron with cross-back straps and dual POS pen/notepad pockets.',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      ProductModel(
        id: 'demo-1006',
        sku: 'ELC-3150',
        name: 'Countertop Cash Drawer (5-Bill / 8-Coin)',
        category: ProductCategory.electronics,
        unitPrice: 89.00,
        costPrice: 54.00,
        stockQuantity: 11,
        lowStockThreshold: 4,
        supplier: 'Ophir Hardware Partners',
        description:
            'Heavy-duty steel cash drawer with RJ11/RJ12 printer kick interface and 3-position key lock.',
        createdAt: now.subtract(const Duration(days: 21)),
        updatedAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }
}
