import '../../domain/entities/product_entity.dart';
import 'product_state.dart';

sealed class ProductEvent {
  const ProductEvent();
}

final class ProductsFetched extends ProductEvent {
  const ProductsFetched();
}

sealed class ProductMutation extends ProductEvent {
  const ProductMutation();
}

final class ProductCreated extends ProductMutation {
  const ProductCreated(this.input);
  final ProductInput input;
}

final class ProductUpdated extends ProductMutation {
  const ProductUpdated(this.product);
  final ProductEntity product;
}

final class ProductDeleted extends ProductMutation {
  const ProductDeleted(this.id);
  final String id;
}

final class ProductsSearchChanged extends ProductEvent {
  const ProductsSearchChanged(this.query);
  final String query;
}

final class ProductsSortChanged extends ProductEvent {
  const ProductsSortChanged(this.sortOption);
  final ProductSortOption sortOption;
}
