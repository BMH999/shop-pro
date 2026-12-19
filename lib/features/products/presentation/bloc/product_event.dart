import 'dart:async';

import 'package:equatable/equatable.dart';

import '../../../../core/config/api_config.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';

/// Base sealed class for all [ProductBloc] events.
sealed class ProductEvent extends Equatable {
  const ProductEvent();

  @override
  List<Object?> get props => [];
}

/// Initial fetch of all products from the Beeceptor CRUD API.
final class ProductsFetched extends ProductEvent {
  const ProductsFetched();
}

/// Pull-to-refresh reload preserving list visibility during refresh.
///
/// Accepts an optional [completer] so `RefreshIndicator` dismisses cleanly
/// even when the refreshed list matches the previous state.
final class ProductsRefreshed extends ProductEvent {
  const ProductsRefreshed({this.completer});

  final Completer<void>? completer;
}

/// Loads the next page of filtered products (infinite scroll / pagination).
final class ProductsLoadMoreRequested extends ProductEvent {
  const ProductsLoadMoreRequested();
}

/// Creates a new product via `POST`.
final class ProductCreated extends ProductEvent {
  const ProductCreated(this.params);

  final CreateProductParams params;

  @override
  List<Object?> get props => [
        params.sku,
        params.name,
        params.category,
        params.unitPrice,
        params.costPrice,
        params.stockQuantity,
        params.lowStockThreshold,
        params.supplier,
        params.description,
      ];
}

/// Performs a full product replacement via `PUT`.
final class ProductUpdated extends ProductEvent {
  const ProductUpdated(this.product);

  final ProductEntity product;

  @override
  List<Object?> get props => [product];
}

/// Optimistically adjusts stock by [delta] (e.g. +1 or -1) via `PATCH`.
final class ProductStockAdjusted extends ProductEvent {
  const ProductStockAdjusted({
    required this.productId,
    required this.delta,
  });

  final String productId;
  final int delta;

  @override
  List<Object?> get props => [productId, delta];
}

/// Optimistically deletes a product via `DELETE` with rollback on error.
final class ProductDeleted extends ProductEvent {
  const ProductDeleted(this.productId);

  final String productId;

  @override
  List<Object?> get props => [productId];
}

/// Seeds 3 realistic retail/POS demo products via `POST` for quick evaluation.
final class DemoProductsSeeded extends ProductEvent {
  const DemoProductsSeeded();
}

/// Updates the search keyword (matches name, SKU, or supplier).
final class ProductsSearchChanged extends ProductEvent {
  const ProductsSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Filters by [StockStatus] (`null` shows all).
final class ProductsStockFilterChanged extends ProductEvent {
  const ProductsStockFilterChanged(this.stockStatus);

  final StockStatus? stockStatus;

  @override
  List<Object?> get props => [stockStatus];
}

/// Filters by [ProductCategory] (`null` shows all).
final class ProductsCategoryFilterChanged extends ProductEvent {
  const ProductsCategoryFilterChanged(this.category);

  final ProductCategory? category;

  @override
  List<Object?> get props => [category];
}

/// Changes inventory sorting order.
final class ProductsSortChanged extends ProductEvent {
  const ProductsSortChanged(this.sortOption);

  final ProductSortOption sortOption;

  @override
  List<Object?> get props => [sortOption];
}

/// Resets search query and active filters.
final class ProductsFiltersCleared extends ProductEvent {
  const ProductsFiltersCleared();
}

/// Updates the Beeceptor CRUD API URL and switches to Live API mode.
final class ApiEndpointUpdated extends ProductEvent {
  const ApiEndpointUpdated(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

/// Switches between [DataSourceMode.liveApi] and [DataSourceMode.demo].
final class DataSourceModeChanged extends ProductEvent {
  const DataSourceModeChanged(this.mode);

  final DataSourceMode mode;

  @override
  List<Object?> get props => [mode];
}

/// Restores the initial curated dummy dataset in Demo mode.
final class DemoDataReset extends ProductEvent {
  const DemoDataReset();
}

/// Duplicates an existing product with a `-COPY` SKU suffix via `POST`.
final class ProductDuplicated extends ProductEvent {
  const ProductDuplicated(this.source);

  final ProductEntity source;

  @override
  List<Object?> get props => [source];
}

/// Restores a recently deleted product when the user taps UNDO.
final class ProductDeleteUndone extends ProductEvent {
  const ProductDeleteUndone(this.product);

  final ProductEntity product;

  @override
  List<Object?> get props => [product];
}

/// Clears one-shot SnackBar feedback after display.
final class ProductFeedbackCleared extends ProductEvent {
  const ProductFeedbackCleared();
}
