import '../../domain/entities/product_entity.dart';

/// Data transfer model for [ProductEntity] with defensive JSON parsing.
///
/// Designed for Beeceptor's schema-flexible CRUD API: gracefully handles
/// numeric or string IDs, stringified numbers, and missing optional keys.
class ProductModel extends ProductEntity {
  const ProductModel({
    required super.id,
    required super.sku,
    required super.name,
    required super.category,
    required super.unitPrice,
    required super.costPrice,
    required super.stockQuantity,
    super.lowStockThreshold,
    super.supplier,
    super.description,
    super.createdAt,
    super.updatedAt,
  });

  factory ProductModel.fromEntity(ProductEntity entity) {
    return ProductModel(
      id: entity.id,
      sku: entity.sku,
      name: entity.name,
      category: entity.category,
      unitPrice: entity.unitPrice,
      costPrice: entity.costPrice,
      stockQuantity: entity.stockQuantity,
      lowStockThreshold: entity.lowStockThreshold,
      supplier: entity.supplier,
      description: entity.description,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['_id'];
    return ProductModel(
      id: rawId?.toString() ?? '',
      sku: (json['sku'] ?? 'SKU-N/A').toString(),
      name: (json['name'] ?? json['title'] ?? 'Unnamed Product').toString(),
      category: ProductCategory.fromApiValue(json['category']?.toString()),
      unitPrice: _tryParseDouble(json['unitPrice'] ?? json['price']),
      costPrice: _tryParseDouble(json['costPrice']),
      stockQuantity: _tryParseInt(json['stockQuantity'] ?? json['stock']),
      lowStockThreshold: _tryParseInt(
        json['lowStockThreshold'],
        fallback: 10,
      ),
      supplier: (json['supplier'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      createdAt: _tryParseDate(json['createdAt']),
      updatedAt: _tryParseDate(json['updatedAt']),
    );
  }

  /// Payload for `POST /api/products` (omits `id` so Beeceptor generates it).
  static Map<String, dynamic> toCreateJson({
    required String sku,
    required String name,
    required ProductCategory category,
    required double unitPrice,
    required double costPrice,
    required int stockQuantity,
    int lowStockThreshold = 10,
    String supplier = '',
    String description = '',
  }) {
    final now = DateTime.now().toUtc().toIso8601String();
    return {
      'sku': sku.trim().toUpperCase(),
      'name': name.trim(),
      'category': category.apiValue,
      'unitPrice': unitPrice,
      'costPrice': costPrice,
      'stockQuantity': stockQuantity,
      'lowStockThreshold': lowStockThreshold,
      'supplier': supplier.trim(),
      'description': description.trim(),
      'createdAt': now,
      'updatedAt': now,
    };
  }

  /// Payload for `PUT /api/products/:id` (full replacement).
  Map<String, dynamic> toUpdateJson() {
    return {
      'id': id,
      'sku': sku.trim().toUpperCase(),
      'name': name.trim(),
      'category': category.apiValue,
      'unitPrice': unitPrice,
      'costPrice': costPrice,
      'stockQuantity': stockQuantity,
      'lowStockThreshold': lowStockThreshold,
      'supplier': supplier.trim(),
      'description': description.trim(),
      'createdAt': createdAt?.toUtc().toIso8601String(),
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  /// Payload for `PATCH /api/products/:id` (partial stock update).
  static Map<String, dynamic> toPatchStockJson(int stockQuantity) {
    return {
      'stockQuantity': stockQuantity,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  static double _tryParseDouble(dynamic value, {double fallback = 0.0}) {
    if (value == null) return fallback;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString().trim()) ?? fallback;
  }

  static int _tryParseInt(dynamic value, {int fallback = 0}) {
    if (value == null) return fallback;
    if (value is int) return value;
    if (value is num) return value.round();
    return int.tryParse(value.toString().trim()) ?? fallback;
  }

  static DateTime? _tryParseDate(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    final str = value.toString().trim();
    if (str.isEmpty) return null;
    return DateTime.tryParse(str);
  }
}
