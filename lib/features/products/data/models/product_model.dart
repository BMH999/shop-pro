import '../../domain/entities/product_entity.dart';

/// Data transfer model for [ProductEntity] compatible with both
/// **DummyJSON** (`https://dummyjson.com/products`) and **Beeceptor** CRUD APIs.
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
    super.thumbnailUrl,
    super.rating,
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
      thumbnailUrl: entity.thumbnailUrl,
      rating: entity.rating,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['_id'];
    final unitPrice = _tryParseDouble(json['unitPrice'] ?? json['price']);
    final hasExplicitCost = json.containsKey('costPrice');
    final costPrice = hasExplicitCost
        ? _tryParseDouble(json['costPrice'])
        : double.parse((unitPrice * 0.62).toStringAsFixed(2));

    final meta = json['meta'];
    final metaCreated = meta is Map ? meta['createdAt'] : null;
    final metaUpdated = meta is Map ? meta['updatedAt'] : null;

    return ProductModel(
      id: rawId?.toString() ?? '',
      sku: (json['sku'] ?? 'SKU-${rawId ?? '000'}').toString(),
      name: (json['name'] ?? json['title'] ?? 'Unnamed Product').toString(),
      category: ProductCategory.fromApiValue(json['category']?.toString()),
      unitPrice: unitPrice,
      costPrice: costPrice,
      stockQuantity: _tryParseInt(json['stockQuantity'] ?? json['stock']),
      lowStockThreshold: _tryParseInt(
        json['lowStockThreshold'],
        fallback: 10,
      ),
      supplier: (json['supplier'] ?? json['brand'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      thumbnailUrl: json['thumbnail']?.toString() ?? json['thumbnailUrl']?.toString(),
      rating: json['rating'] != null ? _tryParseDouble(json['rating']) : null,
      createdAt: _tryParseDate(json['createdAt'] ?? metaCreated),
      updatedAt: _tryParseDate(json['updatedAt'] ?? metaUpdated),
    );
  }

  /// Payload for `POST` (works with both DummyJSON `/products/add` & Beeceptor).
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
      'title': name.trim(),
      'name': name.trim(),
      'category': category.apiValue,
      'price': unitPrice,
      'unitPrice': unitPrice,
      'costPrice': costPrice,
      'stock': stockQuantity,
      'stockQuantity': stockQuantity,
      'lowStockThreshold': lowStockThreshold,
      'brand': supplier.trim(),
      'supplier': supplier.trim(),
      'description': description.trim(),
      'createdAt': now,
      'updatedAt': now,
    };
  }

  /// Payload for `PUT` (full replacement).
  Map<String, dynamic> toUpdateJson() {
    return {
      'sku': sku.trim().toUpperCase(),
      'title': name.trim(),
      'name': name.trim(),
      'category': category.apiValue,
      'price': unitPrice,
      'unitPrice': unitPrice,
      'costPrice': costPrice,
      'stock': stockQuantity,
      'stockQuantity': stockQuantity,
      'lowStockThreshold': lowStockThreshold,
      'brand': supplier.trim(),
      'supplier': supplier.trim(),
      'description': description.trim(),
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };
  }

  /// Payload for `PATCH` (partial stock update).
  static Map<String, dynamic> toPatchStockJson(int stockQuantity) {
    return {
      'stock': stockQuantity,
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
