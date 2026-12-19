import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';

/// Two-tone stock status badge strictly using [AppColors.deepRed] & [AppColors.warmCream].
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
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
    final inverted = onDarkSurface || isDarkTheme;

    final (bg, fg, border, icon) = switch (status) {
      StockStatus.inStock => (
          inverted ? AppColors.warmCream : AppColors.warmCream,
          AppColors.deepRed,
          AppColors.deepRed.withValues(alpha: 0.45),
          Icons.check_circle_rounded,
        ),
      StockStatus.lowStock => (
          inverted
              ? AppColors.warmCream.withValues(alpha: 0.18)
              : AppColors.deepRed.withValues(alpha: 0.12),
          inverted ? AppColors.warmCream : AppColors.deepRed,
          (inverted ? AppColors.warmCream : AppColors.deepRed)
              .withValues(alpha: 0.45),
          Icons.warning_amber_rounded,
        ),
      StockStatus.outOfStock => (
          inverted ? AppColors.warmCream : AppColors.deepRed,
          inverted ? AppColors.deepRed : AppColors.warmCream,
          inverted ? AppColors.warmCream : AppColors.deepRed,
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

/// Compact pill for product category using strictly the two-color palette.
class ProductCategoryBadge extends StatelessWidget {
  const ProductCategoryBadge({
    super.key,
    required this.category,
  });

  final ProductCategory category;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        category.label,
        style: TextStyle(
          color: colorScheme.primary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
