import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product_entity.dart';

/// Semantic badge indicating stock health (In Stock / Low Stock / Out of Stock).
class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({
    super.key,
    required this.status,
  });

  final StockStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (status) {
      StockStatus.inStock => (
          const Color(0xFFDCFCE7),
          const Color(0xFF15803D),
          Icons.check_circle_rounded,
        ),
      StockStatus.lowStock => (
          const Color(0xFFFEF3C7),
          const Color(0xFFB45309),
          Icons.warning_amber_rounded,
        ),
      StockStatus.outOfStock => (
          const Color(0xFFFEE2E2),
          const Color(0xFFB91C1C),
          Icons.error_outline_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact pill for product category.
class ProductCategoryBadge extends StatelessWidget {
  const ProductCategoryBadge({
    super.key,
    required this.category,
  });

  final ProductCategory category;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        category.label,
        style: TextStyle(
          color: theme.colorScheme.onSecondaryContainer,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
