import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../domain/entities/product_entity.dart';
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
      : super(ProductState(dataSourceMode: _apiConfig.mode)) {
    on<ProductsFetched>(_onProductsFetched);
    on<ProductsRefreshed>(_onProductsRefreshed);
    on<ProductCreated>(_onProductCreated);
    on<ProductUpdated>(_onProductUpdated);
    on<ProductStockAdjusted>(_onProductStockAdjusted);
    on<ProductDeleted>(_onProductDeleted);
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
    }
  }

  Future<void> _onProductCreated(
    ProductCreated event,
    Emitter<ProductState> emit,
  ) async {
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final created = await _repository.createProduct(event.params);
      emit(
        state.copyWith(
          status: ProductListStatus.loaded,
          products: [created, ...state.products],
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
      emit(
        state.copyWith(
          products: synced,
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
    final remaining = previous.where((p) => p.id != event.productId).toList();

    emit(state.copyWith(products: remaining, clearFeedback: true));

    try {
      await _repository.deleteProduct(event.productId);
      emit(
        state.copyWith(
          feedback: const ProductFeedback(message: 'Product removed'),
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
    emit(state.copyWith(searchQuery: event.query, clearFeedback: true));
  }

  void _onStockFilterChanged(
    ProductsStockFilterChanged event,
    Emitter<ProductState> emit,
  ) {
    emit(
      state.copyWith(
        stockFilter: event.stockStatus,
        clearStockFilter: event.stockStatus == null,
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
        clearFeedback: true,
      ),
    );
  }

  void _onSortChanged(
    ProductsSortChanged event,
    Emitter<ProductState> emit,
  ) {
    emit(state.copyWith(sortOption: event.sortOption, clearFeedback: true));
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

  void _onFeedbackCleared(
    ProductFeedbackCleared event,
    Emitter<ProductState> emit,
  ) {
    emit(state.copyWith(clearFeedback: true));
  }
}
