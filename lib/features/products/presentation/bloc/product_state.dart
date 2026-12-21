import 'package:equatable/equatable.dart';

import '../../domain/entities/product_entity.dart';

enum ProductListStatus { initial, loading, loaded, failure }

enum ProductSortOption {
  recent('Recently changed'),
  name('Name A–Z'),
  low('Lowest price'),
  high('Highest price'),
  stock('Lowest stock');

  const ProductSortOption(this.label);
  final String label;
}

typedef ProductFeedback = ({String message, bool isError});

class ProductState extends Equatable {
  const ProductState({
    this.products = const [],
    this.status = ProductListStatus.initial,
    this.isSubmitting = false,
    this.searchQuery = '',
    this.sortOption = ProductSortOption.recent,
    this.feedback,
  });
  final List<ProductEntity> products;
  final ProductListStatus status;
  final bool isSubmitting;
  final String searchQuery;
  final ProductSortOption sortOption;
  final ProductFeedback? feedback;

  bool get busy => status == ProductListStatus.loading || isSubmitting;

  List<ProductEntity> get filteredProducts {
    final term = searchQuery.trim().toLowerCase();
    final results = products
        .where(
          (p) =>
              term.isEmpty ||
              p.fields.name.toLowerCase().contains(term) ||
              p.fields.sku.toLowerCase().contains(term),
        )
        .toList();
    switch (sortOption) {
      case ProductSortOption.recent:
        break;
      case ProductSortOption.name:
        results.sort(
          (a, b) => a.fields.name.toLowerCase().compareTo(
            b.fields.name.toLowerCase(),
          ),
        );
      case ProductSortOption.low:
        results.sort(
          (a, b) => a.fields.unitPrice.compareTo(b.fields.unitPrice),
        );
      case ProductSortOption.high:
        results.sort(
          (a, b) => b.fields.unitPrice.compareTo(a.fields.unitPrice),
        );
      case ProductSortOption.stock:
        results.sort(
          (a, b) => a.fields.stockQuantity.compareTo(b.fields.stockQuantity),
        );
    }
    return results;
  }

  ProductState copyWith({
    List<ProductEntity>? products,
    ProductListStatus? status,
    bool? isSubmitting,
    String? searchQuery,
    ProductSortOption? sortOption,
    ProductFeedback? feedback,
  }) => ProductState(
    products: products == null ? this.products : List.unmodifiable(products),
    status: status ?? this.status,
    isSubmitting: isSubmitting ?? this.isSubmitting,
    searchQuery: searchQuery ?? this.searchQuery,
    sortOption: sortOption ?? this.sortOption,
    feedback: feedback,
  );

  @override
  List<Object?> get props => [
    products,
    status,
    isSubmitting,
    searchQuery,
    sortOption,
    feedback,
  ];
}
