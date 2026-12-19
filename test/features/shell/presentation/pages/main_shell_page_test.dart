import 'package:bloc_test/bloc_test.dart';
import 'package:crud_api_integration/core/config/api_config.dart';
import 'package:crud_api_integration/core/theme/app_theme.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_bloc.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_event.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_state.dart';
import 'package:crud_api_integration/features/products/presentation/pages/product_search_page.dart';
import 'package:crud_api_integration/features/shell/presentation/pages/main_shell_page.dart';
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
        .thenReturn('https://dummyjson.com/products');
    when(() => mockBloc.state).thenReturn(
      const ProductState(
        status: ProductListStatus.loaded,
        dataSourceMode: DataSourceMode.liveApi,
        products: [
          ProductEntity(
            id: '1',
            sku: 'BEA-001',
            name: 'Essence Mascara',
            category: ProductCategory.supplies,
            unitPrice: 9.99,
            costPrice: 6.19,
            stockQuantity: 4,
            lowStockThreshold: 10,
            supplier: 'Essence',
          ),
        ],
      ),
    );
  });

  testWidgets('navigates across 3 Bottom Navigation tabs and AppBar search',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<ProductBloc>.value(
          value: mockBloc,
          child: MainShellPage(apiConfig: mockApiConfig),
        ),
      ),
    );

    expect(find.text('Inventory'), findsOneWidget);
    expect(find.text('Analytics'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    // Tapping AppBar search icon pushes dedicated ProductSearchPage
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(ProductSearchPage), findsOneWidget);

    // Return to shell and verify Analytics + Settings tabs
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Business Analytics'), findsOneWidget);
    expect(find.text('Restock Action Center'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('REST API Source (DummyJSON / Beeceptor)'), findsOneWidget);
  });

  testWidgets('renders all screens with zero RenderFlex overflow at 320px width',
      (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    when(() => mockBloc.state).thenReturn(
      const ProductState(
        status: ProductListStatus.loaded,
        dataSourceMode: DataSourceMode.liveApi,
        products: [
          ProductEntity(
            id: '1',
            sku: 'BEA-ESS-ESS-ULTRA-LONG-SKU-0001',
            name: 'Super Long Enterprise POS Product Name That Should Ellipsize Cleanly',
            category: ProductCategory.electronics,
            unitPrice: 12450.99,
            costPrice: 7800.50,
            stockQuantity: 4,
            lowStockThreshold: 10,
            supplier: 'Very Long International Distribution Company Ltd.',
            description: 'Detailed notes for narrow mobile viewport testing.',
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<ProductBloc>.value(
          value: mockBloc,
          child: MainShellPage(apiConfig: mockApiConfig),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open ProductDetailPage from card
    await tester.tap(find.text('BEA-ESS-ESS-ULTRA-LONG-SKU-0001'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Search page
    await tester.tap(find.byIcon(Icons.search_rounded));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Switch to Analytics and Settings
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
