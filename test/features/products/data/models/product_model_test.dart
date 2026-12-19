import 'package:crud_api_integration/features/products/data/models/product_model.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProductModel & ProductEntity business logic', () {
    test('parses complete Beeceptor JSON payload and computes margin/valuation',
        () {
      final json = {
        'id': '83f1a6b994ba9b89e582',
        'sku': 'BEV-1001',
        'name': 'Arabica Espresso Beans (1kg)',
        'category': 'beverages',
        'unitPrice': 25.0,
        'costPrice': 15.0,
        'stockQuantity': 20,
        'lowStockThreshold': 10,
        'supplier': 'Highland Roasters',
        'description': 'Whole espresso beans',
        'createdAt': '2026-12-19T10:00:00.000Z',
        'updatedAt': '2026-12-19T11:00:00.000Z',
      };

      final model = ProductModel.fromJson(json);

      expect(model.id, '83f1a6b994ba9b89e582');
      expect(model.sku, 'BEV-1001');
      expect(model.category, ProductCategory.beverages);
      expect(model.stockStatus, StockStatus.inStock);
      expect(model.profitMarginPercent, closeTo(40.0, 0.01));
      expect(model.inventoryRetailValue, 500.0);
    });

    test('derives lowStock and outOfStock statuses accurately', () {
      const low = ProductModel(
        id: '1',
        sku: 'POS-1',
        name: 'Thermal Paper',
        category: ProductCategory.supplies,
        unitPrice: 10,
        costPrice: 5,
        stockQuantity: 8,
        lowStockThreshold: 10,
      );
      const out = ProductModel(
        id: '2',
        sku: 'POS-2',
        name: 'Scanner',
        category: ProductCategory.electronics,
        unitPrice: 50,
        costPrice: 30,
        stockQuantity: 0,
        lowStockThreshold: 5,
      );

      expect(low.stockStatus, StockStatus.lowStock);
      expect(out.stockStatus, StockStatus.outOfStock);
    });

    test('handles flexible schema with numeric IDs and stringified prices', () {
      final json = <String, dynamic>{
        'id': 99,
        'title': 'Legacy Item',
        'price': '19.99',
        'stock': '7',
        'category': 'unknown_cat',
      };

      final model = ProductModel.fromJson(json);

      expect(model.id, '99');
      expect(model.name, 'Legacy Item');
      expect(model.unitPrice, 19.99);
      expect(model.stockQuantity, 7);
      expect(model.category, ProductCategory.other);
    });

    test('toCreateJson omits id and normalizes SKU uppercase', () {
      final payload = ProductModel.toCreateJson(
        sku: '  bev-202  ',
        name: '  Matcha Powder  ',
        category: ProductCategory.beverages,
        unitPrice: 18.0,
        costPrice: 9.0,
        stockQuantity: 15,
      );

      expect(payload.containsKey('id'), isFalse);
      expect(payload['sku'], 'BEV-202');
      expect(payload['name'], 'Matcha Powder');
      expect(payload['category'], 'beverages');
    });
  });
}
