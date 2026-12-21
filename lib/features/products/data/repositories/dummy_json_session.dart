import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';

/// DummyJSON acknowledges writes but forgets them on the next GET.
/// Keep acknowledged changes for the current app session only.
class DummyJsonSession implements ProductRepository {
  DummyJsonSession(this._api);
  final ProductRepository _api;
  final _changes = <String, ProductEntity>{};
  final _deleted = <String>{};
  int _sequence = 0;

  @override
  Future<List<ProductEntity>> getProducts() async {
    final original = await _api.getProducts();
    return [
      ..._changes.values.toList().reversed,
      for (final p in original)
        if (!_deleted.contains(p.id) && !_changes.containsKey(p.id)) p,
    ];
  }

  ProductEntity _remember(ProductEntity product) {
    _changes.remove(product.id);
    return _changes[product.id] = product;
  }

  @override
  Future<ProductEntity> createProduct(ProductInput input) async {
    final created = await _api.createProduct(input);
    // Repeated POST responses may share the same ID.
    return _remember(
      ProductEntity(
        id: 'local-${++_sequence}',
        fields: created.fields,
        thumbnailUrl: created.thumbnailUrl,
      ),
    );
  }

  @override
  Future<ProductEntity> updateProduct(ProductEntity product) async {
    return _remember(
      product.isLocalDraft ? product : await _api.updateProduct(product),
    );
  }

  @override
  Future<void> deleteProduct(String id) async {
    if (_changes[id]?.isLocalDraft != true) {
      await _api.deleteProduct(id);
      _deleted.add(id);
    }
    _changes.remove(id);
  }
}
