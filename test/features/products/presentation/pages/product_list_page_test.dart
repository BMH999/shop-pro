import 'package:bloc_test/bloc_test.dart';
import 'package:crud_api_integration/core/config/api_config.dart';
import 'package:crud_api_integration/core/error/api_exception.dart';
import 'package:crud_api_integration/core/theme/app_theme.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_bloc.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_event.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_state.dart';
import 'package:crud_api_integration/features/products/presentation/pages/product_list_page.dart';
import 'package:crud_api_integration/features/products/presentation/widgets/inventory_skeleton_loader.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockProductBloc extends MockBloc<ProductEvent, ProductState>
    implements ProductBloc {}

class MockApiConfig extends Mock implements ApiConfig {}

void main() {
  late MockProductBloc mockBloc;
  late MockApiConfig mockApiConfig;

  setUp(() {
    mockBloc = MockProductBloc();
    mockApiConfig = MockApiConfig();
    when(() => mockApiConfig.endpointUrl)
        .thenReturn('https://shoppro.free.beeceptor.com/api/products');
  });

  Widget buildSubject() {
    return MaterialApp(
      theme: AppTheme.light,
      home: BlocProvider<ProductBloc>.value(
        value: mockBloc,
        child: ProductListPage(apiConfig: mockApiConfig),
      ),
    );
  }

  testWidgets('renders InventorySkeletonLoader while loading',
      (tester) async {
    when(() => mockBloc.state)
        .thenReturn(const ProductState(status: ProductListStatus.loading));

    await tester.pumpWidget(buildSubject());

    expect(find.byType(InventorySkeletonLoader), findsOneWidget);
  });

  testWidgets('renders ShopPro product catalog, valuation, and stock badges',
      (tester) async {
    const product = ProductEntity(
      id: 'p1',
      sku: 'BEV-1001',
      name: 'Arabica Espresso Beans',
      category: ProductCategory.beverages,
      unitPrice: 25.00,
      costPrice: 15.00,
      stockQuantity: 6,
      lowStockThreshold: 10,
      supplier: 'Highland Roasters',
    );

    when(() => mockBloc.state).thenReturn(
      const ProductState(
        status: ProductListStatus.loaded,
        products: [product],
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('ShopPro Inventory'), findsOneWidget);
    expect(find.text('Arabica Espresso Beans'), findsOneWidget);
    expect(find.text('BEV-1001'), findsOneWidget);
    expect(find.text('Highland Roasters'), findsOneWidget);
    expect(find.text(r'$150.00'), findsOneWidget); // 25 * 6 valuation
    expect(find.text('Add Product'), findsOneWidget);
  });

  testWidgets('shows Beeceptor configuration CTA on endpointNotConfigured error',
      (tester) async {
    when(() => mockBloc.state).thenReturn(
      const ProductState(
        status: ProductListStatus.failure,
        errorMessage: 'Endpoint not configured yet.',
        errorType: ApiErrorType.endpointNotConfigured,
      ),
    );

    await tester.pumpWidget(buildSubject());

    expect(find.text('Configure Beeceptor CRUD API'), findsOneWidget);
    expect(find.text('Configure API URL'), findsOneWidget);
  });
}
