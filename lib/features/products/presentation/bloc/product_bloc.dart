import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/entities/sale_invoice.dart';
import '../../domain/entities/stock_activity.dart';
import '../../domain/repositories/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

/// BLoC coordinating ShopPro inventory CRUD, search, filtering, sorting,
/// and optimistic stock/delete mutations with automatic rollback.
class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc({
    required ProductRepository repository,
    required ApiConfig apiConfig,
  }) : this._(repository, apiConfig);

  ProductBloc._(this._repository, this._apiConfig)
      : super(
          ProductState(
            dataSourceMode: _apiConfig.mode,
            activities: _repository.getActivities(),
            invoices: _repository.getInvoices(),
          ),
        ) {
    on<ProductsFetched>(_onProductsFetched);
    on<ProductsRefreshed>(_onProductsRefreshed);
    on<ProductsLoadMoreRequested>(_onLoadMoreRequested);
    on<ProductCreated>(_onProductCreated);
    on<ProductUpdated>(_onProductUpdated);
    on<ProductStockAdjusted>(_onProductStockAdjusted);
    on<ProductDeleted>(_onProductDeleted);
    on<ProductDeleteUndone>(_onProductDeleteUndone);
    on<DemoProductsSeeded>(_onDemoProductsSeeded);
    on<ProductsSearchChanged>(_onSearchChanged);
    on<ProductsStockFilterChanged>(_onStockFilterChanged);
    on<ProductsCategoryFilterChanged>(_onCategoryFilterChanged);
    on<ProductsSortChanged>(_onSortChanged);
    on<ProductsFiltersCleared>(_onFiltersCleared);
    on<ApiEndpointUpdated>(_onApiEndpointUpdated);
    on<DataSourceModeChanged>(_onDataSourceModeChanged);
    on<DemoDataReset>(_onDemoDataReset);
    on<ProductDuplicated>(_onProductDuplicated);
    on<CartItemAdded>(_onCartItemAdded);
    on<CartItemQuantityChanged>(_onCartItemQuantityChanged);
    on<CartCleared>(_onCartCleared);
    on<PosCheckoutRequested>(_onPosCheckoutRequested);
    on<PosReceiptDismissed>(_onPosReceiptDismissed);
    on<ProductSelectionToggled>(_onSelectionToggled);
    on<ProductsSelectAllToggled>(_onSelectAllToggled);
    on<ProductsSelectionCleared>(_onSelectionCleared);
    on<ProductsBulkRestocked>(_onBulkRestocked);
    on<ProductsBulkDeleted>(_onBulkDeleted);
    on<ProductFeedbackCleared>(_onFeedbackCleared);
  }

  final ProductRepository _repository;
  final ApiConfig _apiConfig;

  Future<void> _onProductsFetched(
    ProductsFetched event,
    Emitter<ProductState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ProductListStatus.loading,
        clearError: true,
        clearFeedback: true,
      ),
    );

    try {
      final products = await _repository.getProducts();
      emit(
        state.copyWith(
          status: ProductListStatus.loaded,
          products: products,
          isUsingCache: _repository.lastFetchUsedCache,
          visibleCount: state.pageSize,
          isLoadingMore: false,
          clearError: true,
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          status: ProductListStatus.failure,
          errorMessage: e.message,
          errorType: e.type,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: ProductListStatus.failure,
          errorMessage: 'Unexpected error while loading inventory: $e',
          errorType: ApiErrorType.unknown,
        ),
      );
    }
  }

  Future<void> _onProductsRefreshed(
    ProductsRefreshed event,
    Emitter<ProductState> emit,
  ) async {
    try {
      final products = await _repository.getProducts();
      emit(
        state.copyWith(
          status: ProductListStatus.loaded,
          products: products,
          isUsingCache: _repository.lastFetchUsedCache,
          visibleCount: state.pageSize,
          isLoadingMore: false,
          clearError: true,
          clearFeedback: true,
        ),
      );
    } on ApiException catch (e) {
      if (state.products.isEmpty) {
        emit(
          state.copyWith(
            status: ProductListStatus.failure,
            errorMessage: e.message,
            errorType: e.type,
          ),
        );
      } else {
        emit(
          state.copyWith(
            feedback: ProductFeedback(message: e.message, isError: true),
          ),
        );
      }
    } catch (e) {
      emit(
        state.copyWith(
          feedback: ProductFeedback(
            message: 'Failed to refresh inventory: $e',
            isError: true,
          ),
        ),
      );
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onLoadMoreRequested(
    ProductsLoadMoreRequested event,
    Emitter<ProductState> emit,
  ) async {
    if (state.isLoadingMore || !state.hasMore) return;

    emit(state.copyWith(isLoadingMore: true, clearFeedback: true));
    await Future<void>.delayed(const Duration(milliseconds: 220));

    final nextVisible = state.visibleCount + state.pageSize;
    emit(
      state.copyWith(
        visibleCount: nextVisible,
        isLoadingMore: false,
      ),
    );
  }

  Future<void> _onProductCreated(
    ProductCreated event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final created = await _repository.createProduct(event.params);
      final nextActivities = await _recordActivity(
        sku: created.sku,
        productName: created.name,
        type: ActivityType.created,
        delta: created.stockQuantity,
      );
      emit(
        state.copyWith(
          status: ProductListStatus.loaded,
          products: [created, ...state.products],
          activities: nextActivities,
          isSubmitting: false,
          clearError: true,
          feedback: const ProductFeedback(message: 'Product added to inventory'),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(
            message: 'Failed to create product: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onProductUpdated(
    ProductUpdated event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final updated = await _repository.updateProduct(event.product);
      final updatedList = state.products
          .map((item) => item.id == updated.id ? updated : item)
          .toList();
      emit(
        state.copyWith(
          status: ProductListStatus.loaded,
          products: updatedList,
          isSubmitting: false,
          feedback: const ProductFeedback(message: 'Product updated'),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(
            message: 'Failed to update product: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onProductStockAdjusted(
    ProductStockAdjusted event,
    Emitter<ProductState> emit,
  ) async {
    final previous = List<ProductEntity>.from(state.products);
    final index = previous.indexWhere((p) => p.id == event.productId);
    if (index == -1) return;

    final current = previous[index];
    final nextQty = (current.stockQuantity + event.delta).clamp(0, 999999);
    if (nextQty == current.stockQuantity) return;

    // Optimistic update for snappy POS/inventory stock counting.
    final optimistic = current.copyWith(
      stockQuantity: nextQty,
      updatedAt: DateTime.now().toUtc(),
    );
    final optimisticList = List<ProductEntity>.from(previous)
      ..[index] = optimistic;

    emit(state.copyWith(products: optimisticList, clearFeedback: true));

    try {
      final serverProduct = await _repository.patchStockQuantity(
        id: event.productId,
        stockQuantity: nextQty,
      );
      final synced = state.products
          .map((p) => p.id == serverProduct.id ? serverProduct : p)
          .toList();
      final nextActivities = await _recordActivity(
        sku: current.sku,
        productName: current.name,
        type: event.delta >= 5 ? ActivityType.restock : ActivityType.adjustment,
        delta: event.delta,
      );
      emit(
        state.copyWith(
          products: synced,
          activities: nextActivities,
          feedback: ProductFeedback(
            message: '${current.name}: stock updated to $nextQty',
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          products: previous,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          products: previous,
          feedback: ProductFeedback(
            message: 'Failed to adjust stock: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onProductDeleted(
    ProductDeleted event,
    Emitter<ProductState> emit,
  ) async {
    final previous = List<ProductEntity>.from(state.products);
    final deleted = previous.cast<ProductEntity?>().firstWhere(
          (p) => p?.id == event.productId,
          orElse: () => null,
        );
    final remaining = previous.where((p) => p.id != event.productId).toList();

    emit(state.copyWith(products: remaining, clearFeedback: true));

    try {
      await _repository.deleteProduct(event.productId);
      final nextActivities = deleted != null
          ? await _recordActivity(
              sku: deleted.sku,
              productName: deleted.name,
              type: ActivityType.deleted,
              delta: -deleted.stockQuantity,
            )
          : state.activities;
      emit(
        state.copyWith(
          activities: nextActivities,
          feedback: ProductFeedback(
            message: deleted != null
                ? 'Removed "${deleted.name}"'
                : 'Product removed',
            undoProduct: deleted,
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          products: previous,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          products: previous,
          feedback: ProductFeedback(
            message: 'Failed to delete product: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onProductDeleteUndone(
    ProductDeleteUndone event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final p = event.product;
      final restored = await _repository.createProduct(
        CreateProductParams(
          sku: p.sku,
          name: p.name,
          category: p.category,
          unitPrice: p.unitPrice,
          costPrice: p.costPrice,
          stockQuantity: p.stockQuantity,
          lowStockThreshold: p.lowStockThreshold,
          supplier: p.supplier,
          description: p.description,
        ),
      );
      emit(
        state.copyWith(
          status: ProductListStatus.loaded,
          products: [restored, ...state.products],
          isSubmitting: false,
          feedback: ProductFeedback(message: 'Restored "${restored.name}"'),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(
            message: 'Failed to restore product: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onDemoProductsSeeded(
    DemoProductsSeeded event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    const samples = [
      CreateProductParams(
        sku: 'BEV-1001',
        name: 'Arabica Espresso Beans (1kg)',
        category: ProductCategory.beverages,
        unitPrice: 24.50,
        costPrice: 14.00,
        stockQuantity: 36,
        lowStockThreshold: 10,
        supplier: 'Highland Roasters Co.',
        description: 'Medium-dark roast whole beans for café & POS espresso bar.',
      ),
      CreateProductParams(
        sku: 'POS-2040',
        name: 'Thermal Receipt Paper Rolls (80mm)',
        category: ProductCategory.supplies,
        unitPrice: 12.00,
        costPrice: 6.50,
        stockQuantity: 6,
        lowStockThreshold: 10,
        supplier: 'Metro Retail Supplies',
        description: 'Pack of 10 BPA-free thermal paper rolls for POS printers.',
      ),
      CreateProductParams(
        sku: 'ELC-3099',
        name: 'Bluetooth 2D Barcode Scanner',
        category: ProductCategory.electronics,
        unitPrice: 68.00,
        costPrice: 42.00,
        stockQuantity: 0,
        lowStockThreshold: 5,
        supplier: 'Ophir Hardware Partners',
        description: 'Wireless handheld QR/barcode scanner for retail checkout.',
      ),
    ];

    try {
      final createdItems = <ProductEntity>[];
      for (final sample in samples) {
        final created = await _repository.createProduct(sample);
        createdItems.add(created);
      }
      emit(
        state.copyWith(
          status: ProductListStatus.loaded,
          products: [...createdItems, ...state.products],
          isSubmitting: false,
          feedback: const ProductFeedback(
            message: 'Loaded 3 sample retail products',
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(
            message: 'Failed to seed sample products: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  void _onSearchChanged(
    ProductsSearchChanged event,
    Emitter<ProductState> emit,
  ) {
    emit(
      state.copyWith(
        searchQuery: event.query,
        visibleCount: state.pageSize,
        clearFeedback: true,
      ),
    );
  }

  void _onStockFilterChanged(
    ProductsStockFilterChanged event,
    Emitter<ProductState> emit,
  ) {
    emit(
      state.copyWith(
        stockFilter: event.stockStatus,
        clearStockFilter: event.stockStatus == null,
        visibleCount: state.pageSize,
        clearFeedback: true,
      ),
    );
  }

  void _onCategoryFilterChanged(
    ProductsCategoryFilterChanged event,
    Emitter<ProductState> emit,
  ) {
    emit(
      state.copyWith(
        categoryFilter: event.category,
        clearCategoryFilter: event.category == null,
        visibleCount: state.pageSize,
        clearFeedback: true,
      ),
    );
  }

  void _onSortChanged(
    ProductsSortChanged event,
    Emitter<ProductState> emit,
  ) {
    emit(
      state.copyWith(
        sortOption: event.sortOption,
        visibleCount: state.pageSize,
        clearFeedback: true,
      ),
    );
  }

  void _onFiltersCleared(
    ProductsFiltersCleared event,
    Emitter<ProductState> emit,
  ) {
    emit(
      state.copyWith(
        searchQuery: '',
        clearStockFilter: true,
        clearCategoryFilter: true,
        visibleCount: state.pageSize,
        clearFeedback: true,
      ),
    );
  }

  Future<void> _onApiEndpointUpdated(
    ApiEndpointUpdated event,
    Emitter<ProductState> emit,
  ) async {
    await _apiConfig.setEndpointUrl(event.url);
    emit(state.copyWith(dataSourceMode: DataSourceMode.liveApi));
    add(const ProductsFetched());
  }

  Future<void> _onDataSourceModeChanged(
    DataSourceModeChanged event,
    Emitter<ProductState> emit,
  ) async {
    await _apiConfig.setMode(event.mode);
    emit(
      state.copyWith(
        dataSourceMode: event.mode,
        feedback: ProductFeedback(
          message: event.mode == DataSourceMode.demo
              ? 'Switched to Interactive Demo Data'
              : 'Switched to Live Beeceptor API',
        ),
      ),
    );
    add(const ProductsFetched());
  }

  Future<void> _onDemoDataReset(
    DemoDataReset event,
    Emitter<ProductState> emit,
  ) async {
    await _repository.resetDemoData();
    emit(
      state.copyWith(
        feedback: const ProductFeedback(message: 'Demo inventory reset'),
      ),
    );
    add(const ProductsFetched());
  }

  Future<void> _onProductDuplicated(
    ProductDuplicated event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final src = event.source;
      final duplicated = await _repository.createProduct(
        CreateProductParams(
          sku: '${src.sku}-COPY',
          name: '${src.name} (Copy)',
          category: src.category,
          unitPrice: src.unitPrice,
          costPrice: src.costPrice,
          stockQuantity: src.stockQuantity,
          lowStockThreshold: src.lowStockThreshold,
          supplier: src.supplier,
          description: src.description,
        ),
      );
      emit(
        state.copyWith(
          status: ProductListStatus.loaded,
          products: [duplicated, ...state.products],
          isSubmitting: false,
          feedback: ProductFeedback(
            message: 'Duplicated as ${duplicated.sku}',
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(
            message: 'Failed to duplicate product: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  // --- Quick POS Cart Handlers ---

  void _onCartItemAdded(
    CartItemAdded event,
    Emitter<ProductState> emit,
  ) {
    final product = state.products.cast<ProductEntity?>().firstWhere(
          (p) => p?.id == event.productId,
          orElse: () => null,
        );
    if (product == null || product.stockQuantity <= 0) return;

    final currentQty = state.cartItems[event.productId] ?? 0;
    if (currentQty >= product.stockQuantity) {
      emit(
        state.copyWith(
          feedback: ProductFeedback(
            message: 'Max stock (${product.stockQuantity}) reached in cart',
            isError: true,
          ),
        ),
      );
      return;
    }

    final updated = Map<String, int>.from(state.cartItems)
      ..[event.productId] = currentQty + 1;
    emit(
      state.copyWith(
        cartItems: updated,
        feedback: ProductFeedback(message: 'Added "${product.name}" to POS cart'),
      ),
    );
  }

  void _onCartItemQuantityChanged(
    CartItemQuantityChanged event,
    Emitter<ProductState> emit,
  ) {
    final updated = Map<String, int>.from(state.cartItems);
    if (event.quantity <= 0) {
      updated.remove(event.productId);
    } else {
      final product = state.products.cast<ProductEntity?>().firstWhere(
            (p) => p?.id == event.productId,
            orElse: () => null,
          );
      final maxQty = product?.stockQuantity ?? event.quantity;
      updated[event.productId] = event.quantity.clamp(1, maxQty);
    }
    emit(state.copyWith(cartItems: updated, clearFeedback: true));
  }

  void _onCartCleared(
    CartCleared event,
    Emitter<ProductState> emit,
  ) {
    emit(state.copyWith(cartItems: const {}, clearFeedback: true));
  }

  Future<void> _onPosCheckoutRequested(
    PosCheckoutRequested event,
    Emitter<ProductState> emit,
  ) async {
    final lines = state.cartLines;
    if (lines.isEmpty) return;

    final subtotal = state.cartSubtotal;
    final discountAmount = subtotal * (event.discountPercent / 100.0);
    final taxable = (subtotal - discountAmount).clamp(0.0, double.infinity);
    final taxAmount = taxable * ProductState.posTaxRate;
    final grandTotal = taxable + taxAmount;
    final now = DateTime.now().toUtc();

    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    final updatedProducts = List<ProductEntity>.from(state.products);
    var nextActivities = List<StockActivity>.from(state.activities);
    final saleLines = <SaleLineItem>[];

    try {
      for (final line in lines) {
        final nextQty =
            (line.product.stockQuantity - line.quantity).clamp(0, 999999);
        final serverProduct = await _repository.patchStockQuantity(
          id: line.product.id,
          stockQuantity: nextQty,
        );
        final idx = updatedProducts.indexWhere((p) => p.id == line.product.id);
        if (idx != -1) {
          updatedProducts[idx] = serverProduct;
        }
        saleLines.add(
          SaleLineItem(
            sku: line.product.sku,
            productName: line.product.name,
            unitPrice: line.product.unitPrice,
            quantity: line.quantity,
          ),
        );
        nextActivities = [
          StockActivity(
            id: '${DateTime.now().microsecondsSinceEpoch}_${line.product.id}',
            sku: line.product.sku,
            productName: line.product.name,
            type: ActivityType.sale,
            delta: -line.quantity,
            timestamp: now,
            note: 'POS • ${event.paymentMethod.label}',
          ),
          ...nextActivities,
        ];
      }

      final invoiceNum =
          'INV-${(now.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0')}';
      final invoice = SaleInvoice(
        invoiceNumber: invoiceNum,
        items: saleLines,
        subtotal: subtotal,
        discountPercent: event.discountPercent,
        discountAmount: discountAmount,
        taxAmount: taxAmount,
        grandTotal: grandTotal,
        paymentMethod: event.paymentMethod,
        timestamp: now,
      );
      final nextInvoices = [invoice, ...state.invoices];

      await _repository.saveActivities(nextActivities);
      await _repository.saveInvoices(nextInvoices);

      emit(
        state.copyWith(
          products: updatedProducts,
          activities: nextActivities,
          invoices: nextInvoices,
          lastCompletedInvoice: invoice,
          cartItems: const {},
          isSubmitting: false,
          feedback: ProductFeedback(
            message:
                'Receipt $invoiceNum • \$${grandTotal.toStringAsFixed(2)} (${event.paymentMethod.label})',
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(
            message: 'Checkout failed: $e',
            isError: true,
          ),
        ),
      );
    }
  }

  void _onPosReceiptDismissed(
    PosReceiptDismissed event,
    Emitter<ProductState> emit,
  ) {
    emit(state.copyWith(clearLastInvoice: true));
  }

  // --- Multi-Select Bulk Action Handlers ---

  void _onSelectionToggled(
    ProductSelectionToggled event,
    Emitter<ProductState> emit,
  ) {
    final next = Set<String>.from(state.selectedIds);
    if (!next.add(event.productId)) {
      next.remove(event.productId);
    }
    emit(state.copyWith(selectedIds: next, clearFeedback: true));
  }

  void _onSelectAllToggled(
    ProductsSelectAllToggled event,
    Emitter<ProductState> emit,
  ) {
    final allIds = state.filteredProducts.map((p) => p.id).toSet();
    final allSelected =
        allIds.isNotEmpty && state.selectedIds.length >= allIds.length;
    emit(
      state.copyWith(
        selectedIds: allSelected ? const {} : allIds,
        clearFeedback: true,
      ),
    );
  }

  void _onSelectionCleared(
    ProductsSelectionCleared event,
    Emitter<ProductState> emit,
  ) {
    emit(state.copyWith(selectedIds: const {}, clearFeedback: true));
  }

  Future<void> _onBulkRestocked(
    ProductsBulkRestocked event,
    Emitter<ProductState> emit,
  ) async {
    final ids = Set<String>.from(state.selectedIds);
    if (ids.isEmpty) return;

    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    final updatedProducts = List<ProductEntity>.from(state.products);
    var nextActivities = List<StockActivity>.from(state.activities);

    try {
      for (final id in ids) {
        final idx = updatedProducts.indexWhere((p) => p.id == id);
        if (idx == -1) continue;
        final current = updatedProducts[idx];
        final nextQty = current.stockQuantity + event.amount;
        final serverProduct = await _repository.patchStockQuantity(
          id: id,
          stockQuantity: nextQty,
        );
        updatedProducts[idx] = serverProduct;
        nextActivities = [
          StockActivity(
            id: '${DateTime.now().microsecondsSinceEpoch}_$id',
            sku: current.sku,
            productName: current.name,
            type: ActivityType.restock,
            delta: event.amount,
            timestamp: DateTime.now().toUtc(),
            note: 'Bulk Restock',
          ),
          ...nextActivities,
        ];
      }

      await _repository.saveActivities(nextActivities);

      emit(
        state.copyWith(
          products: updatedProducts,
          activities: nextActivities,
          selectedIds: const {},
          isSubmitting: false,
          feedback: ProductFeedback(
            message: 'Restocked ${ids.length} items (+${event.amount} each)',
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    }
  }

  Future<void> _onBulkDeleted(
    ProductsBulkDeleted event,
    Emitter<ProductState> emit,
  ) async {
    final ids = Set<String>.from(state.selectedIds);
    if (ids.isEmpty) return;

    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    final removedItems =
        state.products.where((p) => ids.contains(p.id)).toList();

    try {
      for (final id in ids) {
        await _repository.deleteProduct(id);
      }

      var nextActivities = List<StockActivity>.from(state.activities);
      for (final item in removedItems) {
        nextActivities = [
          StockActivity(
            id: '${DateTime.now().microsecondsSinceEpoch}_${item.id}',
            sku: item.sku,
            productName: item.name,
            type: ActivityType.deleted,
            delta: -item.stockQuantity,
            timestamp: DateTime.now().toUtc(),
            note: 'Bulk Delete',
          ),
          ...nextActivities,
        ];
      }
      await _repository.saveActivities(nextActivities);

      final remaining =
          state.products.where((p) => !ids.contains(p.id)).toList();
      final nextCart = Map<String, int>.from(state.cartItems)
        ..removeWhere((key, _) => ids.contains(key));

      emit(
        state.copyWith(
          products: remaining,
          activities: nextActivities,
          cartItems: nextCart,
          selectedIds: const {},
          isSubmitting: false,
          feedback: ProductFeedback(
            message: 'Removed ${removedItems.length} selected items',
          ),
        ),
      );
    } on ApiException catch (e) {
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: ProductFeedback(message: e.message, isError: true),
        ),
      );
    }
  }

  Future<List<StockActivity>> _recordActivity({
    required String sku,
    required String productName,
    required ActivityType type,
    required int delta,
    String note = '',
  }) async {
    final entry = StockActivity(
      id: '${DateTime.now().microsecondsSinceEpoch}_$sku',
      sku: sku,
      productName: productName,
      type: type,
      delta: delta,
      timestamp: DateTime.now().toUtc(),
      note: note,
    );
    final updated = [entry, ...state.activities];
    await _repository.saveActivities(updated);
    return updated;
  }

  void _onFeedbackCleared(
    ProductFeedbackCleared event,
    Emitter<ProductState> emit,
  ) {
    emit(state.copyWith(clearFeedback: true));
  }
}
