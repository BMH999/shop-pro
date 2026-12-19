import 'package:equatable/equatable.dart';

/// Retail/POS product categories mapped cleanly from DummyJSON & custom APIs.
enum ProductCategory {
  beverages('beverages', 'Beverages'),
  groceries('groceries', 'Groceries'),
  electronics('electronics', 'Electronics'),
  apparel('apparel', 'Apparel'),
  supplies('supplies', 'Supplies'),
  other('other', 'Other');

  const ProductCategory(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ProductCategory fromApiValue(String? value) {
    final normalized = value?.trim().toLowerCase() ?? '';
    if (normalized.isEmpty) return ProductCategory.other;

    for (final c in ProductCategory.values) {
      if (c.apiValue == normalized || c.label.toLowerCase() == normalized) {
        return c;
      }
    }

    // Smart mapping for DummyJSON categories
    if (normalized.contains('phone') ||
        normalized.contains('laptop') ||
        normalized.contains('tablet') ||
        normalized.contains('accessor')) {
      return ProductCategory.electronics;
    }
    if (normalized.contains('shirt') ||
        normalized.contains('dress') ||
        normalized.contains('shoe') ||
        normalized.contains('watch') ||
        normalized.contains('bag') ||
        normalized.contains('top')) {
      return ProductCategory.apparel;
    }
    if (normalized.contains('beauty') ||
        normalized.contains('fragrance') ||
        normalized.contains('skin') ||
        normalized.contains('furniture') ||
        normalized.contains('home') ||
        normalized.contains('kitchen')) {
      return ProductCategory.supplies;
    }
    if (normalized.contains('grocer') || normalized.contains('food')) {
      return ProductCategory.groceries;
    }

    return ProductCategory.other;
  }
}

/// Derived inventory health state based on current stock vs low-stock threshold.
enum StockStatus {
  inStock('In Stock'),
  lowStock('Low Stock'),
  outOfStock('Out of Stock');

  const StockStatus(this.label);

  final String label;
}

/// Sorting options for the inventory list.
enum ProductSortOption {
  newest('Newest'),
  nameAsc('Name (A-Z)'),
  priceLowToHigh('Price: Low to High'),
  priceHighToLow('Price: High to Low'),
  stockLowToHigh('Stock: Low to High');

  const ProductSortOption(this.label);

  final String label;
}

/// Core domain entity representing a retail/POS product in Shop Pro.
class ProductEntity extends Equatable {
  const ProductEntity({
    required this.id,
    required this.sku,
    required this.name,
    required this.category,
    required this.unitPrice,
    required this.costPrice,
    required this.stockQuantity,
    this.lowStockThreshold = 10,
    this.supplier = '',
    this.description = '',
    this.thumbnailUrl,
    this.rating,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String sku;
  final String name;
  final ProductCategory category;
  final double unitPrice;
  final double costPrice;
  final int stockQuantity;
  final int lowStockThreshold;
  final String supplier;
  final String description;
  final String? thumbnailUrl;
  final double? rating;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// Derived stock health indicator for POS/inventory alerting.
  StockStatus get stockStatus {
    if (stockQuantity <= 0) return StockStatus.outOfStock;
    if (stockQuantity <= lowStockThreshold) return StockStatus.lowStock;
    return StockStatus.inStock;
  }

  /// Gross profit margin percentage: `((unitPrice - costPrice) / unitPrice) * 100`.
  double get profitMarginPercent {
    if (unitPrice <= 0) return 0;
    return ((unitPrice - costPrice) / unitPrice) * 100;
  }

  /// Total retail value currently in stock.
  double get inventoryRetailValue => unitPrice * stockQuantity;

  /// Total cost value currently in stock.
  double get inventoryCostValue => costPrice * stockQuantity;

  ProductEntity copyWith({
    String? id,
    String? sku,
    String? name,
    ProductCategory? category,
    double? unitPrice,
    double? costPrice,
    int? stockQuantity,
    int? lowStockThreshold,
    String? supplier,
    String? description,
    String? thumbnailUrl,
    double? rating,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductEntity(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      category: category ?? this.category,
      unitPrice: unitPrice ?? this.unitPrice,
      costPrice: costPrice ?? this.costPrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      supplier: supplier ?? this.supplier,
      description: description ?? this.description,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      rating: rating ?? this.rating,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        sku,
        name,
        category,
        unitPrice,
        costPrice,
        stockQuantity,
        lowStockThreshold,
        supplier,
        description,
        thumbnailUrl,
        rating,
        createdAt,
        updatedAt,
      ];
}
