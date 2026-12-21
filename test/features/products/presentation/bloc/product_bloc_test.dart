import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:crud_api_integration/core/error/api_exception.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:crud_api_integration/features/products/domain/repositories/product_repository.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_bloc.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_event.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Repository extends Mock implements ProductRepository {}

void main() {
  const lamp = ProductInput(
    name: 'Lamp',
    sku: 'L1',
    unitPrice: 10,
    stockQuantity: 2,
  );
  const desk = ProductInput(
    name: 'Desk',
    sku: 'D1',
    unitPrice: 50,
    stockQuantity: 4,
  );
  const first = ProductEntity(id: '1', fields: lamp);
  const second = ProductEntity(id: '2', fields: desk);
  const loaded = ProductState(
    status: ProductListStatus.loaded,
    products: [first, second],
  );
  late _Repository repo;
  setUp(() => repo = _Repository());
  blocTest<ProductBloc, ProductState>(
    'load goes from loading to loaded',
    build: () {
      when(repo.getProducts).thenAnswer((_) async => [first, second]);
      return ProductBloc(repo);
    },
    act: (b) => b.add(const ProductsFetched()),
    expect: () => [
      const ProductState(status: ProductListStatus.loading),
      loaded,
    ],
  );

  for (final refresh in [false, true]) {
    blocTest<ProductBloc, ProductState>(
      refresh
          ? 'failed refresh preserves the list'
          : 'initial load error offers retry',
      build: () {
        when(repo.getProducts).thenThrow(const ApiException('Offline'));
        return ProductBloc(repo);
      },
      seed: () => refresh ? loaded : const ProductState(),
      act: (b) => b.add(const ProductsFetched()),
      verify: (b) {
        expect(
          b.state.status,
          refresh ? ProductListStatus.loaded : ProductListStatus.failure,
        );
        expect(b.state.products, refresh ? loaded.products : isEmpty);
        expect(b.state.feedback?.message, 'Offline');
        expect(b.state.busy, isFalse);
      },
    );
  }

  blocTest<ProductBloc, ProductState>(
    'failed update leaves the original row unchanged',
    build: () {
      when(() => repo.updateProduct(first.withFields(desk)))
          .thenThrow(const ApiException('Rejected'));
      return ProductBloc(repo);
    },
    seed: () => loaded,
    act: (b) => b.add(ProductUpdated(first.withFields(desk))),
    verify: (b) {
      expect(b.state.products, loaded.products);
      expect(b.state.feedback?.isError, isTrue);
      expect(b.state.busy, isFalse);
    },
  );

  test(
    'pending delete blocks other writes and refresh, then rolls back',
    () async {
      final pending = Completer<void>();
      when(repo.getProducts).thenAnswer((_) async => loaded.products);
      when(() => repo.deleteProduct('1')).thenAnswer((_) => pending.future);
      final bloc = ProductBloc(repo);
      addTearDown(bloc.close);
      bloc.add(const ProductsFetched());
      await bloc.stream.firstWhere((s) => s.status == ProductListStatus.loaded);
      bloc.add(const ProductDeleted('1'));
      await bloc.stream.firstWhere((s) => s.isSubmitting);
      expect(bloc.state.products, [second]);
      bloc
        ..add(const ProductCreated(lamp))
        ..add(const ProductsFetched())
        ..add(const ProductsSearchChanged('D1'));
      await bloc.stream.firstWhere((s) => s.searchQuery == 'D1');
      verifyNever(() => repo.createProduct(lamp));
      verify(repo.getProducts).called(1);
      pending.completeError(const ApiException('Connection failed'));
      await bloc.stream.firstWhere((s) => !s.isSubmitting);
      expect(bloc.state.products, loaded.products);
      expect(bloc.state.filteredProducts, [second]);
    },
  );

  test('sorting and filtering do not mutate the original list', () {
    expect(
      loaded.copyWith(sortOption: ProductSortOption.high).filteredProducts,
      [second, first],
    );
    expect(loaded.copyWith(searchQuery: '  l1 ').filteredProducts, [first]);
    expect(loaded.products, [first, second]);
  });
}
