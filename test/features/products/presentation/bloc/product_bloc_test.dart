import 'package:bloc_test/bloc_test.dart';
import 'package:crud_api_integration/core/config/api_config.dart';
import 'package:crud_api_integration/core/error/api_exception.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:crud_api_integration/features/products/domain/entities/sale_invoice.dart';
import 'package:crud_api_integration/features/products/domain/entities/stock_activity.dart';
import 'package:crud_api_integration/features/products/domain/repositories/product_repository.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_bloc.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_event.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProductRepository extends Mock implements ProductRepository {}

class MockApiConfig extends Mock implements ApiConfig {}

class FakeCreateProductParams extends Fake implements CreateProductParams {}

class FakeProductEntity extends Fake implements ProductEntity {}

void main() {
  late MockProductRepository mockRepository;
  late MockApiConfig mockApiConfig;

  final product1 = ProductEntity(
    id: '1',
    sku: 'BEV-1001',
    name: 'Arabica Espresso Beans',
    category: ProductCategory.beverages,
    unitPrice: 24.50,
    costPrice: 14.00,
    stockQuantity: 30,
    lowStockThreshold: 10,
    supplier: 'Highland Roasters',
    updatedAt: DateTime.utc(2026, 12, 19, 12),
  );

  final product2 = ProductEntity(
    id: '2',
    sku: 'POS-2040',
    name: 'Thermal Receipt Paper',
    category: ProductCategory.supplies,
    unitPrice: 12.00,
    costPrice: 6.50,
    stockQuantity: 4,
    lowStockThreshold: 10,
    supplier: 'Metro Retail',
    updatedAt: DateTime.utc(2026, 12, 19, 10),
  );

  setUpAll(() {
    registerFallbackValue(FakeCreateProductParams());
    registerFallbackValue(FakeProductEntity());
  });

  setUp(() {
    mockRepository = MockProductRepository();
    mockApiConfig = MockApiConfig();
    when(() => mockApiConfig.mode).thenReturn(DataSourceMode.liveApi);
    when(() => mockRepository.getActivities()).thenReturn(const []);
    when(() => mockRepository.getInvoices()).thenReturn(const []);
    when(() => mockRepository.lastFetchUsedCache).thenReturn(false);
    when(() => mockRepository.saveActivities(any()))
        .thenAnswer((_) async {});
    when(() => mockRepository.saveInvoices(any()))
        .thenAnswer((_) async {});
  });

  ProductBloc buildBloc() => ProductBloc(
        repository: mockRepository,
        apiConfig: mockApiConfig,
      );

  group('ProductBloc', () {
    blocTest<ProductBloc, ProductState>(
      'emits [loading, loaded] when ProductsFetched succeeds',
      build: () {
        when(() => mockRepository.getProducts())
            .thenAnswer((_) async => [product1, product2]);
        return buildBloc();
      },
      act: (bloc) => bloc.add(const ProductsFetched()),
      expect: () => [
        const ProductState(status: ProductListStatus.loading),
        ProductState(
          status: ProductListStatus.loaded,
          products: [product1, product2],
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'emits [loading, failure] when ProductsFetched throws ApiException',
      build: () {
        when(() => mockRepository.getProducts()).thenThrow(
          const ApiException(
            message: 'Endpoint not configured',
            type: ApiErrorType.endpointNotConfigured,
          ),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const ProductsFetched()),
      expect: () => [
        const ProductState(status: ProductListStatus.loading),
        const ProductState(
          status: ProductListStatus.failure,
          errorMessage: 'Endpoint not configured',
          errorType: ApiErrorType.endpointNotConfigured,
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'adds newly created product on ProductCreated',
      build: () {
        when(() => mockRepository.createProduct(any()))
            .thenAnswer((_) async => product1);
        return buildBloc();
      },
      seed: () =>
          ProductState(status: ProductListStatus.loaded, products: [product2]),
      act: (bloc) => bloc.add(
        const ProductCreated(
          CreateProductParams(
            sku: 'BEV-1001',
            name: 'Arabica Espresso Beans',
            category: ProductCategory.beverages,
            unitPrice: 24.50,
            costPrice: 14.00,
            stockQuantity: 30,
          ),
        ),
      ),
      expect: () => [
        ProductState(
          status: ProductListStatus.loaded,
          products: [product2],
          isSubmitting: true,
        ),
        isA<ProductState>()
            .having((s) => s.products, 'products', [product1, product2])
            .having((s) => s.isSubmitting, 'isSubmitting', false)
            .having((s) => s.activities, 'activities', hasLength(1)),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'optimistically adjusts stock and rolls back on server failure',
      build: () {
        when(
          () => mockRepository.patchStockQuantity(id: '1', stockQuantity: 31),
        ).thenThrow(
          const ApiException(
            message: 'Server error',
            type: ApiErrorType.serverError,
          ),
        );
        return buildBloc();
      },
      seed: () =>
          ProductState(status: ProductListStatus.loaded, products: [product1]),
      act: (bloc) => bloc.add(
        const ProductStockAdjusted(productId: '1', delta: 1),
      ),
      expect: () => [
        isA<ProductState>().having(
          (s) => s.products.first.stockQuantity,
          'optimistic stock',
          31,
        ),
        ProductState(
          status: ProductListStatus.loaded,
          products: [product1],
          feedback:
              const ProductFeedback(message: 'Server error', isError: true),
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'optimistically deletes product and restores on failure',
      build: () {
        when(() => mockRepository.deleteProduct('1')).thenThrow(
          const ApiException(
            message: 'Network error',
            type: ApiErrorType.network,
          ),
        );
        return buildBloc();
      },
      seed: () => ProductState(
        status: ProductListStatus.loaded,
        products: [product1, product2],
      ),
      act: (bloc) => bloc.add(const ProductDeleted('1')),
      expect: () => [
        ProductState(status: ProductListStatus.loaded, products: [product2]),
        ProductState(
          status: ProductListStatus.loaded,
          products: [product1, product2],
          feedback:
              const ProductFeedback(message: 'Network error', isError: true),
        ),
      ],
    );

    blocTest<ProductBloc, ProductState>(
      'filters by low stock & search and sorts by price ascending',
      build: buildBloc,
      seed: () => ProductState(
        status: ProductListStatus.loaded,
        products: [product1, product2],
      ),
      act: (bloc) {
        bloc.add(const ProductsStockFilterChanged(StockStatus.lowStock));
        bloc.add(const ProductsSearchChanged('pos-2040'));
        bloc.add(const ProductsSortChanged(ProductSortOption.priceLowToHigh));
      },
      verify: (bloc) {
        expect(bloc.state.filteredProducts, [product2]);
        expect(bloc.state.lowStockCount, 1);
        expect(bloc.state.totalInventoryValue, closeTo(783.0, 0.01));
      },
    );

    blocTest<ProductBloc, ProductState>(
      'duplicates a product with -COPY SKU suffix',
      build: () {
        when(() => mockRepository.createProduct(any())).thenAnswer(
          (_) async => product1.copyWith(
            id: '3',
            sku: 'BEV-1001-COPY',
            name: 'Arabica Espresso Beans (Copy)',
          ),
        );
        return buildBloc();
      },
      seed: () =>
          ProductState(status: ProductListStatus.loaded, products: [product1]),
      act: (bloc) => bloc.add(ProductDuplicated(product1)),
      verify: (bloc) {
        expect(bloc.state.products, hasLength(2));
        expect(bloc.state.products.first.sku, 'BEV-1001-COPY');
      },
    );

    blocTest<ProductBloc, ProductState>(
      'switches data source mode and reloads products',
      build: () {
        when(() => mockApiConfig.setMode(DataSourceMode.demo))
            .thenAnswer((_) async {});
        when(() => mockRepository.getProducts())
            .thenAnswer((_) async => [product1, product2]);
        return buildBloc();
      },
      act: (bloc) =>
          bloc.add(const DataSourceModeChanged(DataSourceMode.demo)),
      verify: (bloc) {
        expect(bloc.state.dataSourceMode, DataSourceMode.demo);
        expect(bloc.state.status, ProductListStatus.loaded);
        expect(bloc.state.products, hasLength(2));
      },
    );

    blocTest<ProductBloc, ProductState>(
      'paginates filtered products and loads next page on ProductsLoadMoreRequested',
      build: buildBloc,
      seed: () => ProductState(
        status: ProductListStatus.loaded,
        products: List.generate(
          10,
          (i) => product1.copyWith(id: 'id-$i', sku: 'SKU-$i'),
        ),
        pageSize: 4,
        visibleCount: 4,
      ),
      act: (bloc) => bloc.add(const ProductsLoadMoreRequested()),
      wait: const Duration(milliseconds: 300),
      verify: (bloc) {
        expect(bloc.state.visibleCount, 8);
        expect(bloc.state.paginatedProducts, hasLength(8));
        expect(bloc.state.hasMore, isTrue);
      },
    );

    blocTest<ProductBloc, ProductState>(
      'restores deleted product on ProductDeleteUndone',
      build: () {
        when(() => mockRepository.createProduct(any()))
            .thenAnswer((_) async => product1);
        return buildBloc();
      },
      seed: () =>
          ProductState(status: ProductListStatus.loaded, products: [product2]),
      act: (bloc) => bloc.add(ProductDeleteUndone(product1)),
      verify: (bloc) {
        expect(bloc.state.products, hasLength(2));
        expect(bloc.state.products.first.sku, 'BEV-1001');
      },
    );

    blocTest<ProductBloc, ProductState>(
      'completes POS checkout, deducts stock, clears cart, and logs sale activity',
      build: () {
        when(
          () => mockRepository.patchStockQuantity(id: '1', stockQuantity: 28),
        ).thenAnswer((_) async => product1.copyWith(stockQuantity: 28));
        return buildBloc();
      },
      seed: () => ProductState(
        status: ProductListStatus.loaded,
        products: [product1],
        cartItems: const {'1': 2},
      ),
      act: (bloc) => bloc.add(
        const PosCheckoutRequested(
          discountPercent: 10,
          paymentMethod: PaymentMethod.kbzPay,
        ),
      ),
      verify: (bloc) {
        expect(bloc.state.products.first.stockQuantity, 28);
        expect(bloc.state.cartItems, isEmpty);
        expect(bloc.state.activities, hasLength(1));
        expect(bloc.state.activities.first.type, ActivityType.sale);
        expect(bloc.state.activities.first.delta, -2);
        expect(bloc.state.invoices, hasLength(1));
        expect(bloc.state.invoices.first.paymentMethod, PaymentMethod.kbzPay);
        expect(bloc.state.invoices.first.discountPercent, 10);
        expect(bloc.state.lastCompletedInvoice, isNotNull);
      },
    );

    blocTest<ProductBloc, ProductState>(
      'bulk restocks selected items and logs audit entries',
      build: () {
        when(
          () => mockRepository.patchStockQuantity(id: '1', stockQuantity: 40),
        ).thenAnswer((_) async => product1.copyWith(stockQuantity: 40));
        when(
          () => mockRepository.patchStockQuantity(id: '2', stockQuantity: 14),
        ).thenAnswer((_) async => product2.copyWith(stockQuantity: 14));
        return buildBloc();
      },
      seed: () => ProductState(
        status: ProductListStatus.loaded,
        products: [product1, product2],
        selectedIds: const {'1', '2'},
      ),
      act: (bloc) => bloc.add(const ProductsBulkRestocked(amount: 10)),
      verify: (bloc) {
        expect(bloc.state.selectedIds, isEmpty);
        expect(bloc.state.products[0].stockQuantity, 40);
        expect(bloc.state.products[1].stockQuantity, 14);
        expect(bloc.state.activities, hasLength(2));
      },
    );

    blocTest<ProductBloc, ProductState>(
      'sets isUsingCache when repository falls back to offline cache',
      build: () {
        when(() => mockRepository.getProducts())
            .thenAnswer((_) async => [product1]);
        when(() => mockRepository.lastFetchUsedCache).thenReturn(true);
        return buildBloc();
      },
      act: (bloc) => bloc.add(const ProductsFetched()),
      verify: (bloc) {
        expect(bloc.state.isUsingCache, isTrue);
        expect(bloc.state.products, [product1]);
      },
    );
  });
}
