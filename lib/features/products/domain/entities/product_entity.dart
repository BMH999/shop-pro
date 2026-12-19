import 'package:equatable/equatable.dart';

/// Retail/POS product categories tailored for SME shop & restaurant inventory.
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
    final normalized = value?.trim().toLowerCase();
    return ProductCategory.values.firstWhere(
      (c) => c.apiValue == normalized || c.label.toLowerCase() == normalized,
      orElse: () => ProductCategory.other,
    );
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

/// Core domain entity representing a retail/POS product in ShopPro Inventory.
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
        createdAt,
        updatedAt,
      ];
}
