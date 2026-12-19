import 'package:bloc_test/bloc_test.dart';
import 'package:crud_api_integration/core/theme/app_theme.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_bloc.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_event.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_state.dart';
import 'package:crud_api_integration/features/products/presentation/pages/product_detail_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockProductBloc extends MockBloc<ProductEvent, ProductState>
    implements ProductBloc {}

void main() {
  late MockProductBloc mockBloc;

  setUp(() {
    mockBloc = MockProductBloc();
  });

  testWidgets('renders financial breakdown, stock health bar, and quick restock CTA',
      (tester) async {
    const lowStockProduct = ProductEntity(
      id: 'demo-1002',
      sku: 'POS-2040',
      name: 'Thermal Receipt Paper Rolls (80mm)',
      category: ProductCategory.supplies,
      unitPrice: 14.00,
      costPrice: 7.00,
      stockQuantity: 4,
      lowStockThreshold: 10,
      supplier: 'Metro Retail Supplies',
      description: 'BPA-free 80mm thermal rolls',
    );

    when(() => mockBloc.state).thenReturn(
      const ProductState(
        status: ProductListStatus.loaded,
        products: [lowStockProduct],
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<ProductBloc>.value(
          value: mockBloc,
          child: const ProductDetailPage(productId: 'demo-1002'),
        ),
      ),
    );

    expect(find.text('Thermal Receipt Paper Rolls (80mm)'), findsOneWidget);
    expect(find.text('POS-2040'), findsOneWidget);
    expect(find.text('50.0%'), findsOneWidget); // Gross margin
    expect(find.text('Stock Health & Controls'), findsOneWidget);
    expect(find.text('Quick Restock to Optimal (+16 units)'), findsOneWidget);
  });
}
