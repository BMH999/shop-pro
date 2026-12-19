import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/product_entity.dart';
import 'product_badges.dart';

/// Clean, responsive, overflow-safe card with 1:1 [AspectRatio] shimmer thumbnail.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onIncrementStock,
    required this.onDecrementStock,
    this.onLongPress,
    this.onAddToCart,
    this.isSelected = false,
    this.onEdit,
    this.onDelete,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback onIncrementStock;
  final VoidCallback onDecrementStock;
  final VoidCallback? onLongPress;
  final VoidCallback? onAddToCart;
  final bool isSelected;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  IconData _categoryIcon(ProductCategory category) {
    return switch (category) {
      ProductCategory.beverages => Icons.local_cafe_rounded,
      ProductCategory.groceries => Icons.shopping_basket_rounded,
      ProductCategory.electronics => Icons.qr_code_scanner_rounded,
      ProductCategory.apparel => Icons.checkroom_rounded,
      ProductCategory.supplies => Icons.receipt_long_rounded,
      ProductCategory.other => Icons.inventory_2_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
    final hasThumb = product.thumbnailUrl != null &&
        product.thumbnailUrl!.trim().isNotEmpty;

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected
              ? AppColors.red
              : (isDark ? AppColors.darkBorder : AppColors.border),
          width: isSelected ? 2.0 : 1.0,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 56,
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          color: isDark ? AppColors.darkBg : AppColors.redTint,
                          child: hasThumb
                              ? Image.network(
                                  product.thumbnailUrl!,
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, progress) {
                                    if (progress == null) return child;
                                    return const ShimmerBox(
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(12),
                                      ),
                                    );
                                  },
                                  errorBuilder: (_, _, _) => Icon(
                                    _categoryIcon(product.category),
                                    color: AppColors.red,
                                    size: 24,
                                  ),
                                )
                              : Icon(
                                  _categoryIcon(product.category),
                                  color: AppColors.red,
                                  size: 24,
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                product.sku,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: AppColors.red,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            StockStatusBadge(status: product.stockStatus),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (product.supplier.trim().isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            product.supplier,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        currency.format(product.unitPrice),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (onAddToCart != null && !isSelected) ...[
                    IconButton(
                      tooltip: 'Add to POS cart',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints(
                        minWidth: 34,
                        minHeight: 34,
                      ),
                      padding: EdgeInsets.zero,
                      style: IconButton.styleFrom(
                        backgroundColor: product.stockQuantity > 0
                            ? AppColors.redTint
                            : null,
                      ),
                      iconSize: 18,
                      color: AppColors.red,
                      onPressed:
                          product.stockQuantity > 0 ? onAddToCart : null,
                      icon: const Icon(Icons.add_shopping_cart_rounded),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (isSelected)
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.red,
                      size: 24,
                    )
                  else
                    _QuickStockStepper(
                      quantity: product.stockQuantity,
                      onDecrement:
                          product.stockQuantity > 0 ? onDecrementStock : null,
                      onIncrement: onIncrementStock,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickStockStepper extends StatelessWidget {
  const _QuickStockStepper({
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int quantity;
  final VoidCallback? onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : AppColors.offWhite,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Decrease stock',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: EdgeInsets.zero,
            iconSize: 16,
            onPressed: onDecrement,
            icon: const Icon(Icons.remove_rounded),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '$quantity',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          IconButton(
            tooltip: 'Increase stock',
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            padding: EdgeInsets.zero,
            iconSize: 16,
            onPressed: onIncrement,
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),
    );
  }
}
