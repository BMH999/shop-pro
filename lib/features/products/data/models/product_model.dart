import '../../domain/entities/product_entity.dart';

/// DummyJSON uses title, price and stock as wire names.
Map<String, dynamic> productPayload(ProductInput fields) => {
  'title': fields.name,
  'sku': fields.sku,
  'price': fields.unitPrice,
  'stock': fields.stockQuantity,
  'category': fields.category,
  'description': fields.description,
};

ProductEntity decodeProduct(Object? json) {
  if (json
      case {
        'id': int id,
        'title': String name,
        'price': num price,
        'stock': int stock,
      }
      when id > 0 &&
          name.trim().isNotEmpty &&
          price.isFinite &&
          price >= 0 &&
          stock >= 0) {
    final data = json as Map;
    return ProductEntity(
      id: id.toString(),
      thumbnailUrl: data['thumbnail'] is String ? data['thumbnail'] : null,
      fields: ProductInput(
        name: name,
        sku: data['sku'] is String ? data['sku'] : 'SKU-$id',
        unitPrice: price.toDouble(),
        stockQuantity: stock,
        category: data['category'] is String ? data['category'] : 'other',
        description: data['description'] is String ? data['description'] : '',
      ),
    );
  }
  throw const FormatException('Invalid product response');
}
