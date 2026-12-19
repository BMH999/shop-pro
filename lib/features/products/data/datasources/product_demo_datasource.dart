import '../../../../core/error/api_exception.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';

/// In-memory stateful dummy datasource for instant offline/demo evaluation.
///
/// Preloaded with 14 curated SME Retail & POS inventory records so pagination,
/// infinite scroll, search, filtering, and stock alerts work out-of-the-box.
class ProductDemoDataSource {
  ProductDemoDataSource() : _items = _buildInitialSeed();

  final List<ProductModel> _items;
  int _nextId = 1015;

  Future<List<ProductModel>> getProducts() async {
    await Future<void>.delayed(const Duration(milliseconds: 220));
    return List<ProductModel>.unmodifiable(_items);
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 140));
    final lower = query.trim().toLowerCase();
    if (lower.isEmpty) return List<ProductModel>.unmodifiable(_items);
    return _items
        .where(
          (p) =>
              p.name.toLowerCase().contains(lower) ||
              p.sku.toLowerCase().contains(lower) ||
              p.supplier.toLowerCase().contains(lower) ||
              p.category.label.toLowerCase().contains(lower),
        )
        .toList();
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

  /// Restores the default 14-item curated SME/POS dummy dataset.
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
            'Single-origin medium-dark roast whole beans tailored for café & restaurant espresso bars.',
        createdAt: now.subtract(const Duration(days: 12)),
        updatedAt: now.subtract(const Duration(hours: 1)),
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
            'Pack of 10 BPA-free high-contrast thermal rolls compatible with standard 80mm POS printers.',
        createdAt: now.subtract(const Duration(days: 9)),
        updatedAt: now.subtract(const Duration(hours: 2)),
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
            'Bluetooth + 2.4GHz handheld scanner supporting 1D/2D barcodes and mobile payment QR codes.',
        createdAt: now.subtract(const Duration(days: 18)),
        updatedAt: now.subtract(const Duration(hours: 3)),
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
            'Creamy micro-foam plant-based milk formulated for specialty coffee drinks.',
        createdAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(hours: 4)),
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
            'Water-resistant heavy cotton canvas apron with cross-back straps and dual POS pockets.',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now.subtract(const Duration(hours: 5)),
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
        updatedAt: now.subtract(const Duration(hours: 6)),
      ),
      ProductModel(
        id: 'demo-1007',
        sku: 'BEV-1045',
        name: 'Ceremonial Matcha Powder (250g)',
        category: ProductCategory.beverages,
        unitPrice: 32.00,
        costPrice: 19.00,
        stockQuantity: 18,
        lowStockThreshold: 8,
        supplier: 'Kyoto Leaf Imports',
        description:
            'First-harvest stone-ground green tea powder ideal for iced matcha lattes and desserts.',
        createdAt: now.subtract(const Duration(days: 14)),
        updatedAt: now.subtract(const Duration(hours: 7)),
      ),
      ProductModel(
        id: 'demo-1008',
        sku: 'SUP-2110',
        name: 'Biodegradable Takeaway Cups 12oz (500ct)',
        category: ProductCategory.supplies,
        unitPrice: 38.00,
        costPrice: 22.50,
        stockQuantity: 5,
        lowStockThreshold: 8,
        supplier: 'EcoPack Myanmar',
        description:
            'Double-wall compostable kraft paper cups with spill-proof snap lids.',
        createdAt: now.subtract(const Duration(days: 11)),
        updatedAt: now.subtract(const Duration(hours: 8)),
      ),
      ProductModel(
        id: 'demo-1009',
        sku: 'ELC-3220',
        name: '80mm USB + LAN Thermal Kitchen Printer',
        category: ProductCategory.electronics,
        unitPrice: 115.00,
        costPrice: 72.00,
        stockQuantity: 7,
        lowStockThreshold: 3,
        supplier: 'Ophir Hardware Partners',
        description:
            'High-speed 260mm/s auto-cutter kitchen order ticket printer with audible buzzer.',
        createdAt: now.subtract(const Duration(days: 25)),
        updatedAt: now.subtract(const Duration(hours: 9)),
      ),
      ProductModel(
        id: 'demo-1010',
        sku: 'GRC-4205',
        name: 'Pure Madagascar Vanilla Syrup (750ml)',
        category: ProductCategory.groceries,
        unitPrice: 13.50,
        costPrice: 7.40,
        stockQuantity: 28,
        lowStockThreshold: 10,
        supplier: 'GreenValley Distributors',
        description:
            'Artisanal cane-sugar flavoring syrup for specialty beverages and pastries.',
        createdAt: now.subtract(const Duration(days: 8)),
        updatedAt: now.subtract(const Duration(hours: 10)),
      ),
      ProductModel(
        id: 'demo-1011',
        sku: 'APP-5088',
        name: 'Staff Polo Uniform Shirt (Charcoal)',
        category: ProductCategory.apparel,
        unitPrice: 18.00,
        costPrice: 9.20,
        stockQuantity: 0,
        lowStockThreshold: 6,
        supplier: 'Yangon Textile Studio',
        description:
            'Breathable piqué knit staff uniform polo with embroidered chest pocket.',
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now.subtract(const Duration(hours: 11)),
      ),
      ProductModel(
        id: 'demo-1012',
        sku: 'SUP-2190',
        name: 'Adhesive Barcode Label Roll (1000 Labels)',
        category: ProductCategory.supplies,
        unitPrice: 9.50,
        costPrice: 4.10,
        stockQuantity: 54,
        lowStockThreshold: 15,
        supplier: 'Metro Retail Supplies',
        description:
            'Direct-thermal 50x30mm smudge-resistant SKU barcode stickers for retail shelving.',
        createdAt: now.subtract(const Duration(days: 17)),
        updatedAt: now.subtract(const Duration(hours: 12)),
      ),
      ProductModel(
        id: 'demo-1013',
        sku: 'BEV-1088',
        name: 'Cold Brew Concentrate Bottle (1L)',
        category: ProductCategory.beverages,
        unitPrice: 16.00,
        costPrice: 8.50,
        stockQuantity: 15,
        lowStockThreshold: 6,
        supplier: 'Highland Roasters Co.',
        description:
            '18-hour slow-steeped smooth cold brew coffee concentrate yielding 8 servings per bottle.',
        createdAt: now.subtract(const Duration(days: 5)),
        updatedAt: now.subtract(const Duration(hours: 13)),
      ),
      ProductModel(
        id: 'demo-1014',
        sku: 'OTH-9001',
        name: 'Acrylic Tabletop QR Menu Stand (A5)',
        category: ProductCategory.other,
        unitPrice: 6.50,
        costPrice: 2.80,
        stockQuantity: 32,
        lowStockThreshold: 10,
        supplier: 'Metro Retail Supplies',
        description:
            'Crystal-clear T-shape tabletop stand for digital QR menus and contactless payment codes.',
        createdAt: now.subtract(const Duration(days: 19)),
        updatedAt: now.subtract(const Duration(hours: 14)),
      ),
    ];
  }
}
