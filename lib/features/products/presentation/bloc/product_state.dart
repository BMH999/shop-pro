import 'package:equatable/equatable.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/sale_invoice.dart';
import '../../domain/entities/stock_activity.dart';

/// Lifecycle status of the inventory dashboard.
enum ProductListStatus {
  initial,
  loading,
  loaded,
  failure,
}

/// One-shot transient SnackBar feedback, optionally carrying an UNDO payload.
class ProductFeedback extends Equatable {
  const ProductFeedback({
    required this.message,
    this.isError = false,
    this.undoProduct,
  });

  final String message;
  final bool isError;
  final ProductEntity? undoProduct;

  @override
  List<Object?> get props => [message, isError, undoProduct];
}

/// Immutable state managed by [ProductBloc].
class ProductState extends Equatable {
  const ProductState({
    this.status = ProductListStatus.initial,
    this.dataSourceMode = DataSourceMode.liveApi,
    this.isUsingCache = false,
    this.products = const [],
    this.activities = const [],
    this.invoices = const [],
    this.lastCompletedInvoice,
    this.cartItems = const {},
    this.selectedIds = const {},
    this.searchQuery = '',
    this.stockFilter,
    this.categoryFilter,
    this.sortOption = ProductSortOption.newest,
    this.pageSize = defaultPageSize,
    this.visibleCount = defaultPageSize,
    this.isLoadingMore = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.errorType,
    this.feedback,
  });

  static const int defaultPageSize = 6;
  static const double posTaxRate = 0.05;

  final ProductListStatus status;
  final DataSourceMode dataSourceMode;
  final bool isUsingCache;
  final List<ProductEntity> products;
  final List<StockActivity> activities;
  final List<SaleInvoice> invoices;
  final SaleInvoice? lastCompletedInvoice;
  final Map<String, int> cartItems;
  final Set<String> selectedIds;
  final String searchQuery;
  final StockStatus? stockFilter;
  final ProductCategory? categoryFilter;
  final ProductSortOption sortOption;
  final int pageSize;
  final int visibleCount;
  final bool isLoadingMore;
  final bool isSubmitting;
  final String? errorMessage;
  final ApiErrorType? errorType;
  final ProductFeedback? feedback;

  /// Products filtered by search, stock status, category, and sorted by [sortOption].
  List<ProductEntity> get filteredProducts {
    final normalizedQuery = searchQuery.trim().toLowerCase();

    final list = products.where((product) {
      if (stockFilter != null && product.stockStatus != stockFilter) {
        return false;
      }
      if (categoryFilter != null && product.category != categoryFilter) {
        return false;
      }
      if (normalizedQuery.isNotEmpty) {
        final matchesName =
            product.name.toLowerCase().contains(normalizedQuery);
        final matchesSku = product.sku.toLowerCase().contains(normalizedQuery);
        final matchesSupplier =
            product.supplier.toLowerCase().contains(normalizedQuery);
        if (!matchesName && !matchesSku && !matchesSupplier) {
          return false;
        }
      }
      return true;
    }).toList();

    switch (sortOption) {
      case ProductSortOption.newest:
        list.sort((a, b) {
          final aDate = a.updatedAt ?? a.createdAt;
          final bDate = b.updatedAt ?? b.createdAt;
          if (aDate == null && bDate == null) return 0;
          if (aDate == null) return 1;
          if (bDate == null) return -1;
          return bDate.compareTo(aDate);
        });
      case ProductSortOption.nameAsc:
        list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      case ProductSortOption.priceLowToHigh:
        list.sort((a, b) => a.unitPrice.compareTo(b.unitPrice));
      case ProductSortOption.priceHighToLow:
        list.sort((a, b) => b.unitPrice.compareTo(a.unitPrice));
      case ProductSortOption.stockLowToHigh:
        list.sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));
    }

    return list;
  }

  /// Current paginated slice of [filteredProducts].
  List<ProductEntity> get paginatedProducts =>
      filteredProducts.take(visibleCount).toList();

  /// Whether more items are available to load in the next page.
  bool get hasMore => visibleCount < filteredProducts.length;

  bool get hasActiveFilters =>
      searchQuery.trim().isNotEmpty ||
      stockFilter != null ||
      categoryFilter != null;

  int get totalSkus => products.length;
  int get inStockCount =>
      products.where((p) => p.stockStatus == StockStatus.inStock).length;
  int get lowStockCount =>
      products.where((p) => p.stockStatus == StockStatus.lowStock).length;
  int get outOfStockCount =>
      products.where((p) => p.stockStatus == StockStatus.outOfStock).length;

  /// Total retail inventory valuation across all SKUs.
  double get totalInventoryValue =>
      products.fold(0.0, (sum, p) => sum + p.inventoryRetailValue);

  /// Total units currently on hand.
  int get totalUnitsOnHand =>
      products.fold(0, (sum, p) => sum + p.stockQuantity);

  // --- Multi-Select Getters ---
  bool get isSelectionMode => selectedIds.isNotEmpty;

  // --- POS Cart Getters ---
  int get cartTotalItems =>
      cartItems.values.fold(0, (sum, qty) => sum + qty);

  List<({ProductEntity product, int quantity})> get cartLines {
    final result = <({ProductEntity product, int quantity})>[];
    for (final entry in cartItems.entries) {
      final product = products.cast<ProductEntity?>().firstWhere(
            (p) => p?.id == entry.key,
            orElse: () => null,
          );
      if (product != null && entry.value > 0) {
        result.add((product: product, quantity: entry.value));
      }
    }
    return result;
  }

  double get cartSubtotal => cartLines.fold(
        0.0,
        (sum, line) => sum + (line.product.unitPrice * line.quantity),
      );

  double get cartTax => cartSubtotal * posTaxRate;

  double get cartGrandTotal => cartSubtotal + cartTax;

  // --- Sales KPI Getters ---
  double get totalSalesRevenue =>
      invoices.fold(0.0, (sum, inv) => sum + inv.grandTotal);

  int get totalOrderCount => invoices.length;

  ProductState copyWith({
    ProductListStatus? status,
    DataSourceMode? dataSourceMode,
    bool? isUsingCache,
    List<ProductEntity>? products,
    List<StockActivity>? activities,
    List<SaleInvoice>? invoices,
    SaleInvoice? lastCompletedInvoice,
    bool clearLastInvoice = false,
    Map<String, int>? cartItems,
    Set<String>? selectedIds,
    String? searchQuery,
    StockStatus? stockFilter,
    bool clearStockFilter = false,
    ProductCategory? categoryFilter,
    bool clearCategoryFilter = false,
    ProductSortOption? sortOption,
    int? pageSize,
    int? visibleCount,
    bool? isLoadingMore,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
    ApiErrorType? errorType,
    ProductFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return ProductState(
      status: status ?? this.status,
      dataSourceMode: dataSourceMode ?? this.dataSourceMode,
      isUsingCache: isUsingCache ?? this.isUsingCache,
      products: products ?? this.products,
      activities: activities ?? this.activities,
      invoices: invoices ?? this.invoices,
      lastCompletedInvoice: clearLastInvoice
          ? null
          : (lastCompletedInvoice ?? this.lastCompletedInvoice),
      cartItems: cartItems ?? this.cartItems,
      selectedIds: selectedIds ?? this.selectedIds,
      searchQuery: searchQuery ?? this.searchQuery,
      stockFilter:
          clearStockFilter ? null : (stockFilter ?? this.stockFilter),
      categoryFilter:
          clearCategoryFilter ? null : (categoryFilter ?? this.categoryFilter),
      sortOption: sortOption ?? this.sortOption,
      pageSize: pageSize ?? this.pageSize,
      visibleCount: visibleCount ?? this.visibleCount,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      errorType: clearError ? null : (errorType ?? this.errorType),
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
    );
  }

  @override
  List<Object?> get props => [
        status,
        dataSourceMode,
        isUsingCache,
        products,
        activities,
        invoices,
        lastCompletedInvoice,
        cartItems,
        selectedIds,
        searchQuery,
        stockFilter,
        categoryFilter,
        sortOption,
        pageSize,
        visibleCount,
        isLoadingMore,
        isSubmitting,
        errorMessage,
        errorType,
        feedback,
      ];
}
