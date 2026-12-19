import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/pos_receipt_dialog.dart';
import '../widgets/product_badges.dart';
import 'product_detail_page.dart';

/// Executive POS Analytics dashboard with financial metrics, category
/// valuation bars, and a one-tap Restock Action Center.
class InventoryAnalyticsPage extends StatelessWidget {
  const InventoryAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Analytics'),
      ),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          if (state.status == ProductListStatus.initial ||
              state.status == ProductListStatus.loading) {
            return SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 880),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                    children: const [
                      ShimmerBox(
                        height: 146,
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                      SizedBox(height: 20),
                      ShimmerBox(width: 180, height: 18),
                      SizedBox(height: 10),
                      ShimmerBox(
                        height: 180,
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                      SizedBox(height: 20),
                      ShimmerBox(width: 160, height: 18),
                      SizedBox(height: 10),
                      ShimmerBox(
                        height: 82,
                        borderRadius: BorderRadius.all(Radius.circular(16)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          final products = state.products;
          final totalRetail = state.totalInventoryValue;
          final totalCost = products.fold<double>(
            0.0,
            (sum, p) => sum + p.inventoryCostValue,
          );
          final estProfit = totalRetail - totalCost;
          final avgMargin = products.isEmpty
              ? 0.0
              : products.fold<double>(
                    0.0,
                    (sum, p) => sum + p.profitMarginPercent,
                  ) /
                  products.length;

          // Category valuation aggregation
          final categoryTotals = <ProductCategory, double>{};
          final categoryCounts = <ProductCategory, int>{};
          for (final p in products) {
            categoryTotals[p.category] =
                (categoryTotals[p.category] ?? 0) + p.inventoryRetailValue;
            categoryCounts[p.category] = (categoryCounts[p.category] ?? 0) + 1;
          }
          final sortedCategories = categoryTotals.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          // Items needing restock
          final restockItems = products
              .where((p) => p.stockStatus != StockStatus.inStock)
              .toList()
            ..sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    // Executive Red Highlight Card
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.red, AppColors.redDark],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Estimated Gross Profit Potential',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: AppColors.white.withValues(alpha: 0.85),
                            ),
                          ),
                          const SizedBox(height: 6),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              currency.format(estProfit),
                              style: theme.textTheme.headlineMedium?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.6,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _BannerStat(
                                  label: 'Retail Value',
                                  value: currency.format(totalRetail),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _BannerStat(
                                  label: 'Cost Basis',
                                  value: currency.format(totalCost),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _BannerStat(
                                  label: 'Avg Margin',
                                  value: '${avgMargin.toStringAsFixed(1)}%',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Category Valuation Breakdown
                    Text(
                      'Inventory Value by Category',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: sortedCategories.isEmpty
                            ? const Text('No inventory data yet.')
                            : Column(
                                children: sortedCategories.map((entry) {
                                  final ratio = totalRetail > 0
                                      ? (entry.value / totalRetail)
                                          .clamp(0.0, 1.0)
                                      : 0.0;
                                  final count = categoryCounts[entry.key] ?? 0;
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                '${entry.key.label} ($count)',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme
                                                    .textTheme.bodyMedium
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              currency.format(entry.value),
                                              style: theme.textTheme.bodyMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.red,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: LinearProgressIndicator(
                                            value: ratio,
                                            minHeight: 8,
                                            color: AppColors.red,
                                            backgroundColor: AppColors.redSoft,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Restock Action Center
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Restock Action Center',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (restockItems.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${restockItems.length}',
                              style: const TextStyle(
                                color: AppColors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (restockItems.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                color: AppColors.red,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'All SKUs are healthy and above their low-stock thresholds.',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ...restockItems.map((item) {
                        final optimal =
                            (item.lowStockThreshold * 2).clamp(20, 500);
                        final delta =
                            (optimal - item.stockQuantity).clamp(1, 500);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Card(
                            margin: EdgeInsets.zero,
                            child: ListTile(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => BlocProvider.value(
                                      value: context.read<ProductBloc>(),
                                      child: ProductDetailPage(
                                        productId: item.id,
                                      ),
                                    ),
                                  ),
                                );
                              },
                              title: Text(
                                item.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    StockStatusBadge(status: item.stockStatus),
                                    Text(
                                      '${item.stockQuantity} left',
                                      style: theme.textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                              trailing: FilledButton(
                                onPressed: () {
                                  context.read<ProductBloc>().add(
                                        ProductStockAdjusted(
                                          productId: item.id,
                                          delta: delta,
                                        ),
                                      );
                                },
                                child: Text('+$delta'),
                              ),
                            ),
                          ),
                        );
                      }),
                    const SizedBox(height: 20),

                    // POS Sales & Recent Invoices (ZayMate Style)
                    if (state.invoices.isNotEmpty) ...[
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'POS Sales & Invoices',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${currency.format(state.totalSalesRevenue)} (${state.totalOrderCount})',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.red,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Card(
                        child: Column(
                          children: state.invoices.take(5).map((inv) {
                            final timeLabel = DateFormat('MMM d, h:mm a')
                                .format(inv.timestamp.toLocal());
                            return ListTile(
                              dense: true,
                              onTap: () => PosReceiptDialog.show(context, inv),
                              leading: const CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.redTint,
                                child: Icon(
                                  Icons.receipt_long_rounded,
                                  size: 16,
                                  color: AppColors.red,
                                ),
                              ),
                              title: Text(
                                '${inv.invoiceNumber} • ${inv.paymentMethod.label}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${inv.totalUnits} items • $timeLabel',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Text(
                                currency.format(inv.grandTotal),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.red,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],

                    // Stock Movement & Audit Log
                    Text(
                      'Recent Stock Activity',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (state.activities.isEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Sales, restocks, and edits will appear here.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      Card(
                        child: Column(
                          children: state.activities.take(8).map((activity) {
                            final sign = activity.delta > 0 ? '+' : '';
                            final timeLabel = DateFormat('MMM d, h:mm a')
                                .format(activity.timestamp.toLocal());
                            return ListTile(
                              dense: true,
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.redTint,
                                child: Icon(
                                  activity.delta < 0
                                      ? Icons.south_east_rounded
                                      : Icons.north_east_rounded,
                                  size: 16,
                                  color: AppColors.red,
                                ),
                              ),
                              title: Text(
                                activity.productName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(
                                '${activity.type.label} • $timeLabel',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              trailing: Text(
                                '$sign${activity.delta}',
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: activity.delta < 0
                                      ? AppColors.red
                                      : theme.colorScheme.onSurface,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BannerStat extends StatelessWidget {
  const _BannerStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: AppColors.white.withValues(alpha: 0.78),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
