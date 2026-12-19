import 'package:bloc_test/bloc_test.dart';
import 'package:crud_api_integration/core/config/api_config.dart';
import 'package:crud_api_integration/core/theme/app_theme.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_bloc.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_event.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_state.dart';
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
        .thenReturn('https://shoppro.free.beeceptor.com/api/products');
    when(() => mockBloc.state).thenReturn(
      const ProductState(
        status: ProductListStatus.loaded,
        dataSourceMode: DataSourceMode.demo,
        products: [
          ProductEntity(
            id: 'p1',
            sku: 'BEV-1001',
            name: 'Arabica Espresso Beans',
            category: ProductCategory.beverages,
            unitPrice: 24.50,
            costPrice: 14.00,
            stockQuantity: 4,
            lowStockThreshold: 10,
            supplier: 'Highland Roasters',
          ),
        ],
      ),
    );
  });

  testWidgets('navigates cleanly across all 4 Bottom Navigation tabs',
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
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Analytics'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Smart Search'), findsOneWidget);

    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('Business Analytics'), findsOneWidget);
    expect(find.text('Restock Action Center'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Data Source & Beeceptor REST API'), findsOneWidget);
  });
}
