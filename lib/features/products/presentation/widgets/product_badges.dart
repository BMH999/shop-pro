import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';

/// Stock status badge:
/// - `In Stock`: Frost (`#E4F0F6`) neutral pill
/// - `Low Stock` (warning): Deep Red (`#D62828`) tinted warning pill
/// - `Out of Stock` (alert): Solid Deep Red (`#D62828`) alert pill
class StockStatusBadge extends StatelessWidget {
  const StockStatusBadge({
    super.key,
    required this.status,
    this.onDarkSurface = false,
  });

  final StockStatus status;
  final bool onDarkSurface;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final (bg, fg, border, icon) = switch (status) {
      StockStatus.inStock => (
          onDarkSurface
              ? AppColors.warmCream
              : (isDark
                  ? AppColors.frost.withValues(alpha: 0.16)
                  : AppColors.warmCream),
          isDark && !onDarkSurface ? AppColors.frost : AppColors.ink,
          (isDark && !onDarkSurface ? AppColors.frost : AppColors.ink)
              .withValues(alpha: 0.18),
          Icons.check_circle_rounded,
        ),
      StockStatus.lowStock => (
          AppColors.deepRed.withValues(alpha: onDarkSurface ? 0.20 : 0.12),
          onDarkSurface ? AppColors.warmCream : AppColors.deepRed,
          (onDarkSurface ? AppColors.warmCream : AppColors.deepRed)
              .withValues(alpha: 0.45),
          Icons.warning_amber_rounded,
        ),
      StockStatus.outOfStock => (
          AppColors.deepRed,
          AppColors.warmCream,
          AppColors.deepRed,
          Icons.error_outline_rounded,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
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

/// Compact pill for product category styled in Frost (`#E4F0F6`) / Warm Cream (`#FFF3E0`).
class ProductCategoryBadge extends StatelessWidget {
  const ProductCategoryBadge({
    super.key,
    required this.category,
  });

  final ProductCategory category;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.frost.withValues(alpha: 0.14)
            : AppColors.warmCream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: (isDark ? AppColors.frost : AppColors.ink)
              .withValues(alpha: 0.12),
        ),
      ),
      child: Text(
        category.label,
        style: TextStyle(
          color: isDark ? AppColors.frost : AppColors.ink,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
