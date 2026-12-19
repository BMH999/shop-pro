import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';

/// Executive White & Red inventory KPI header.
class InventorySummaryHeader extends StatelessWidget {
  const InventorySummaryHeader({
    super.key,
    required this.totalSkus,
    required this.inStockCount,
    required this.lowStockCount,
    required this.outOfStockCount,
    required this.totalInventoryValue,
    required this.totalUnitsOnHand,
    required this.selectedFilter,
    required this.onFilterSelected,
  });

  final int totalSkus;
  final int inStockCount;
  final int lowStockCount;
  final int outOfStockCount;
  final double totalInventoryValue;
  final int totalUnitsOnHand;
  final StockStatus? selectedFilter;
  final ValueChanged<StockStatus?> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.red, AppColors.redDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.inventory_2_rounded,
                  color: AppColors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Inventory Valuation',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: AppColors.white.withValues(alpha: 0.86),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      currency.format(totalInventoryValue),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$totalUnitsOnHand',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Units on hand',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.white.withValues(alpha: 0.82),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _KpiTile(
                label: 'All SKUs',
                count: totalSkus,
                isAlert: false,
                isSelected: selectedFilter == null,
                onTap: () => onFilterSelected(null),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiTile(
                label: 'In Stock',
                count: inStockCount,
                isAlert: false,
                isSelected: selectedFilter == StockStatus.inStock,
                onTap: () => onFilterSelected(
                  selectedFilter == StockStatus.inStock
                      ? null
                      : StockStatus.inStock,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiTile(
                label: 'Low Stock',
                count: lowStockCount,
                isAlert: true,
                isSelected: selectedFilter == StockStatus.lowStock,
                onTap: () => onFilterSelected(
                  selectedFilter == StockStatus.lowStock
                      ? null
                      : StockStatus.lowStock,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _KpiTile(
                label: 'Out',
                count: outOfStockCount,
                isAlert: true,
                isSelected: selectedFilter == StockStatus.outOfStock,
                onTap: () => onFilterSelected(
                  selectedFilter == StockStatus.outOfStock
                      ? null
                      : StockStatus.outOfStock,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.count,
    required this.isAlert,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isAlert;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final fill = isSelected
        ? AppColors.red
        : (isDark ? AppColors.darkSurface : AppColors.white);
    final countColor = isSelected
        ? AppColors.white
        : (isAlert && count > 0
            ? AppColors.red
            : (isDark ? AppColors.white : AppColors.ink));
    final labelColor = isSelected
        ? AppColors.white.withValues(alpha: 0.9)
        : (isDark ? AppColors.white.withValues(alpha: 0.72) : AppColors.inkMuted);
    final borderColor = isSelected
        ? AppColors.red
        : (isAlert && count > 0
            ? AppColors.red.withValues(alpha: 0.35)
            : (isDark ? AppColors.darkBorder : AppColors.border));

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: borderColor,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: countColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: labelColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
