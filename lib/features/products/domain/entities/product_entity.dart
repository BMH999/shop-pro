import 'package:equatable/equatable.dart';

class ProductInput extends Equatable {
  const ProductInput({
    required this.name,
    required this.sku,
    required this.unitPrice,
    required this.stockQuantity,
    this.category = 'other',
    this.description = '',
  });

  final String name, sku, category, description;
  final double unitPrice;
  final int stockQuantity;

  @override
  List<Object> get props => [
    name,
    sku,
    unitPrice,
    stockQuantity,
    category,
    description,
  ];
}

class ProductEntity extends Equatable {
  const ProductEntity({
    required this.id,
    required this.fields,
    this.thumbnailUrl,
  });
  final String id;
  final ProductInput fields;
  final String? thumbnailUrl;
  bool get isLocalDraft => id.startsWith('local-');

  ProductEntity withFields(ProductInput value) =>
      ProductEntity(id: id, fields: value, thumbnailUrl: thumbnailUrl);

  @override
  List<Object?> get props => [id, fields, thumbnailUrl];
}
