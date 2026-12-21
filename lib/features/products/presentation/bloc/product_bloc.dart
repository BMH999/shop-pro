import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/api_exception.dart';
import '../../domain/repositories/product_repository.dart';
import 'product_event.dart';
import 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  ProductBloc(this._repository) : super(const ProductState()) {
    on<ProductsFetched>(_fetch);
    on<ProductMutation>(_write);
    on<ProductsSearchChanged>(
      (event, emit) => emit(state.copyWith(searchQuery: event.query)),
    );
    on<ProductsSortChanged>(
      (event, emit) => emit(state.copyWith(sortOption: event.sortOption)),
    );
  }

  final ProductRepository _repository;

  ProductFeedback _failure(Object error) => (
    message: error is ApiException
        ? error.message
        : 'Something went wrong. Please retry.',
    isError: true,
  );

  Future<void> _fetch(ProductsFetched event, Emitter<ProductState> emit) async {
    if (state.busy) return;
    final refreshing = state.status == ProductListStatus.loaded;
    emit(state.copyWith(status: ProductListStatus.loading));
    try {
      final products = await _repository.getProducts();
      emit(
        state.copyWith(status: ProductListStatus.loaded, products: products),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          status: refreshing
              ? ProductListStatus.loaded
              : ProductListStatus.failure,
          feedback: _failure(error),
        ),
      );
    }
  }

  Future<void> _write(ProductMutation event, Emitter<ProductState> emit) async {
    // Set busy before the first await so another write cannot race a rollback.
    if (state.busy || state.status != ProductListStatus.loaded) return;
    final before = state.products;
    final visible = event is ProductDeleted
        ? before.where((p) => p.id != event.id).toList()
        : before;
    emit(state.copyWith(isSubmitting: true, products: visible));
    try {
      final products = [...visible];
      final String message;
      switch (event) {
        case ProductCreated(:final input):
          products.insert(0, await _repository.createProduct(input));
          message = 'Product created';
        case ProductUpdated(:final product):
          final updated = await _repository.updateProduct(product);
          products.removeWhere((p) => p.id == updated.id);
          products.insert(0, updated);
          message = updated.isLocalDraft
              ? 'Local product updated'
              : 'Product updated';
        case ProductDeleted(:final id):
          await _repository.deleteProduct(id);
          message = 'Product deleted';
      }
      emit(
        state.copyWith(
          products: products,
          isSubmitting: false,
          feedback: (message: message, isError: false),
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          products: before,
          isSubmitting: false,
          feedback: _failure(error),
        ),
      );
    }
  }
}
