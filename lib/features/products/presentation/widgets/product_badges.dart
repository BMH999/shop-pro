import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';

/// Semantic stock status badge styled with Ophir IT Solutions' Green, Gold & Crimson.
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

    final (bg, fg, icon) = switch (status) {
      StockStatus.inStock => (
          onDarkSurface || isDark
              ? AppColors.ophirGreen.withValues(alpha: 0.24)
              : AppColors.mintTint,
          onDarkSurface || isDark
              ? const Color(0xFF9BE78F)
              : AppColors.ophirDeepGreen,
          Icons.check_circle_rounded,
        ),
      StockStatus.lowStock => (
          onDarkSurface || isDark
              ? AppColors.ophirGold.withValues(alpha: 0.22)
              : AppColors.warningSoft,
          onDarkSurface || isDark
              ? AppColors.ophirGold
              : AppColors.warningText,
          Icons.warning_amber_rounded,
        ),
      StockStatus.outOfStock => (
          onDarkSurface || isDark
              ? AppColors.danger.withValues(alpha: 0.24)
              : AppColors.dangerSoft,
          onDarkSurface || isDark ? const Color(0xFFFF8A96) : AppColors.danger,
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

/// Compact pill for product category in Ophir's soft mint tone.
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
        color: isDark ? AppColors.darkBorder : AppColors.mintSoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        category.label,
        style: TextStyle(
          color: isDark ? AppColors.mintCanvas : AppColors.ophirForest,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
