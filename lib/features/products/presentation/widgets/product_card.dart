import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/product_entity.dart';
import 'product_badges.dart';

/// Clean, responsive, overflow-safe product card with 1:1 [AspectRatio]
/// shimmer thumbnail, stock readout, and optional quick POS cart action.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.onTap,
    this.onLongPress,
    this.onAddToCart,
    this.isSelected = false,
  });

  final ProductEntity product;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onAddToCart;
  final bool isSelected;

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
                  Text(
                    '${product.stockQuantity} in stock',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.red,
                      size: 22,
                    ),
                  ] else if (onAddToCart != null) ...[
                    const SizedBox(width: 8),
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
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
