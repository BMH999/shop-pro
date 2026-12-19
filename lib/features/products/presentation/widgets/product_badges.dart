import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';

/// Clean White & Red stock status badge.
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
              ? AppColors.white.withValues(alpha: 0.18)
              : (isDark ? AppColors.darkBorder : AppColors.offWhite),
          onDarkSurface
              ? AppColors.white
              : (isDark ? AppColors.white : AppColors.ink),
          onDarkSurface
              ? AppColors.white.withValues(alpha: 0.35)
              : (isDark ? AppColors.darkBorder : AppColors.border),
          Icons.check_circle_rounded,
        ),
      StockStatus.lowStock => (
          onDarkSurface
              ? AppColors.white
              : (isDark
                  ? AppColors.red.withValues(alpha: 0.22)
                  : AppColors.redTint),
          AppColors.red,
          AppColors.red.withValues(alpha: 0.35),
          Icons.warning_amber_rounded,
        ),
      StockStatus.outOfStock => (
          onDarkSurface ? AppColors.white : AppColors.red,
          onDarkSurface ? AppColors.red : AppColors.white,
          onDarkSurface ? AppColors.white : AppColors.red,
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

/// Compact pill for product category in crisp White/Red tint.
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
        color: isDark ? AppColors.darkBorder : AppColors.redTint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        category.label,
        style: TextStyle(
          color: isDark ? AppColors.white : AppColors.red,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
