// Opt-in network check. This test always targets DummyJSON's simulated API.
// Run with flutter test tool/dummyjson_contract_test.dart
import 'package:crud_api_integration/core/network/request_log.dart';
import 'package:crud_api_integration/features/products/data/datasources/product_remote_datasource.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('live product CRUD against the non-persistent DummyJSON API', () async {
    final log = RequestLog();
    const timeout = Duration(seconds: 15);
    final dio = Dio(
      BaseOptions(
        connectTimeout: timeout,
        receiveTimeout: timeout,
        sendTimeout: timeout,
      ),
    )..interceptors.add(log);
    addTearDown(() => dio.close(force: true));
    final api = ProductApi(dio);
    final items = await api.getProducts();
    expect(items, isNotEmpty);
    final original = items.first;
    const title = 'Shop Pro interview fixture';
    final created = await api.createProduct(
      const ProductInput(
        sku: 'TEST-01',
        name: title,
        unitPrice: 12.50,
        stockQuantity: 3,
      ),
    );
    expect(created.id, isNotEmpty);
    expect(created.fields.name, title);
    // POST IDs cannot be addressed on DummyJSON. Use a server fixture.
    final edited = original.withFields(created.fields);
    final updated = await api.updateProduct(edited);
    expect(updated.id, original.id);
    expect(updated.fields.name, title);
    await api.deleteProduct(original.id);
    expect(log.entries.reversed.map((r) => r.method), [
      'GET',
      'POST',
      'PUT',
      'DELETE',
    ]);
    for (final entry in log.entries.reversed) {
      expect(entry.status, inInclusiveRange(200, 299));
      // ignore: avoid_print
      print(
        '${entry.method} ${entry.path} ${entry.status} (${entry.milliseconds} ms)',
      );
    }
  }, timeout: const Timeout(Duration(seconds: 90)));
}
