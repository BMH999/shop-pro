import 'package:crud_api_integration/features/products/data/models/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const data = {
    'id': 1,
    'title': 'Serum',
    'category': 'skin-care',
    'price': 10,
    'stock': 0,
    'sku': 'A1',
    'description': 'Sample',
  };
  test('round trip preserves API category and zero stock', () {
    final product = decodeProduct(data);
    expect(product.id, '1');
    expect(product.fields.category, 'skin-care');
    expect(product.fields.stockQuantity, 0);
    expect({'id': 1, ...productPayload(product.fields)}, data);
  });
  test('missing optional metadata has safe defaults', () {
    final product = decodeProduct({
      'id': 2,
      'title': 'Desk',
      'price': 0,
      'stock': 1,
    });
    expect(product.fields.sku, 'SKU-2');
    expect(product.thumbnailUrl, isNull);
  });
  test('reject missing IDs, invalid prices and negative inventory', () {
    for (final input in [
      null,
      {},
      {...data, 'id': null},
      {...data, 'stock': -1},
      {...data, 'price': double.nan},
    ]) {
      expect(() => decodeProduct(input), throwsFormatException);
    }
  });
}
