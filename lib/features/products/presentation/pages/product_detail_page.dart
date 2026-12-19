import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/shimmer_box.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/product_badges.dart';
import '../widgets/product_form_sheet.dart';

/// Rich, clean product detail screen featuring stock health progress,
/// financial margin breakdown, one-tap restock, duplicate, edit, and delete.
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.productId});

  final String productId;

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

  Future<void> _copyToClipboard(
    BuildContext context,
    String label,
    String value,
  ) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$label copied: $value'),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _handleEdit(BuildContext context, ProductEntity product) async {
    final result =
        await ProductFormSheet.show(context, initialProduct: product);
    if (result != null && context.mounted) {
      context.read<ProductBloc>().add(ProductUpdated(result.applyTo(product)));
    }
  }

  Future<void> _handleDelete(
    BuildContext context,
    ProductEntity product,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text(
          'Remove "${product.name}" (${product.sku}) from inventory? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<ProductBloc>().add(ProductDeleted(product.id));
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        final product = state.products.cast<ProductEntity?>().firstWhere(
              (p) => p?.id == productId,
              orElse: () => null,
            );

        if (product == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product Details')),
            body: const Center(child: Text('Product no longer exists.')),
          );
        }

        final theme = Theme.of(context);
        final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
        final dateTimeFormat = DateFormat('MMM d, y • h:mm a');
        final unitProfit = product.unitPrice - product.costPrice;

        final optimalStock = (product.lowStockThreshold * 2).clamp(20, 500);
        final stockRatio = (product.stockQuantity / optimalStock).clamp(0.0, 1.0);
        final restockDelta = (optimalStock - product.stockQuantity).clamp(1, 500);

        const bannerFill = AppColors.red;
        const bannerInk = AppColors.white;
        const healthColor = AppColors.red;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Product Details'),
            actions: [
              IconButton(
                tooltip: 'Duplicate product',
                icon: const Icon(Icons.copy_all_rounded),
                onPressed: () {
                  context.read<ProductBloc>().add(ProductDuplicated(product));
                  Navigator.of(context).pop();
                },
              ),
              IconButton(
                tooltip: 'Edit product',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _handleEdit(context, product),
              ),
              IconButton(
                tooltip: 'Delete product',
                icon: Icon(
                  Icons.delete_outline,
                  color: theme.colorScheme.error,
                ),
                onPressed: () => _handleDelete(context, product),
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                children: [
                  // Identity Banner
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: bannerFill,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: 56,
                                  child: AspectRatio(
                                    aspectRatio: 1,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Container(
                                        color: bannerInk.withValues(alpha: 0.16),
                                        child: product.thumbnailUrl != null &&
                                                product.thumbnailUrl!
                                                    .trim()
                                                    .isNotEmpty
                                            ? Image.network(
                                                product.thumbnailUrl!,
                                                fit: BoxFit.cover,
                                                loadingBuilder:
                                                    (context, child, progress) {
                                                  if (progress == null) {
                                                    return child;
                                                  }
                                                  return const ShimmerBox(
                                                    borderRadius:
                                                        BorderRadius.all(
                                                      Radius.circular(14),
                                                    ),
                                                  );
                                                },
                                                errorBuilder: (_, _, _) => Icon(
                                                  _categoryIcon(
                                                      product.category),
                                                  color: bannerInk,
                                                  size: 26,
                                                ),
                                              )
                                            : Icon(
                                                _categoryIcon(product.category),
                                                color: bannerInk,
                                                size: 26,
                                              ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      InkWell(
                                        onTap: () => _copyToClipboard(
                                          context,
                                          'SKU',
                                          product.sku,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Flexible(
                                              child: Text(
                                                product.sku,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: theme
                                                    .textTheme.labelMedium
                                                    ?.copyWith(
                                                  color: bannerInk.withValues(
                                                      alpha: 0.92),
                                                  fontWeight: FontWeight.w700,
                                                  letterSpacing: 0.6,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.copy_rounded,
                                              size: 13,
                                              color: bannerInk.withValues(
                                                  alpha: 0.78),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        product.category.label,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color:
                                              bannerInk.withValues(alpha: 0.8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                StockStatusBadge(
                                  status: product.stockStatus,
                                  onDarkSurface: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              product.name,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: bannerInk,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.3,
                              ),
                            ),
                            if (product.supplier.trim().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(
                                    Icons.local_shipping_outlined,
                                    size: 15,
                                    color: bannerInk.withValues(alpha: 0.82),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      product.supplier,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        color:
                                            bannerInk.withValues(alpha: 0.88),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                  const SizedBox(height: 16),

                  // Financial Insights 2x2 Grid
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          label: 'Selling Price',
                          value: currency.format(product.unitPrice),
                          subtitle: 'Retail unit price',
                          valueColor: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricCard(
                          label: 'Unit Cost',
                          value: currency.format(product.costPrice),
                          subtitle: 'Supplier cost',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _MetricCard(
                          label: 'Gross Margin',
                          value:
                              '${product.profitMarginPercent.toStringAsFixed(1)}%',
                          subtitle: '${currency.format(unitProfit)} / unit',
                          valueColor: AppColors.red,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _MetricCard(
                          label: 'Stock Value',
                          value: currency.format(product.inventoryRetailValue),
                          subtitle:
                              'Cost: ${currency.format(product.inventoryCostValue)}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Stock Level & Quick Adjustment Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Stock Health & Controls',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${product.stockQuantity} / $optimalStock',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: healthColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: stockRatio,
                              minHeight: 8,
                              color: healthColor,
                              backgroundColor:
                                  healthColor.withValues(alpha: 0.14),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _StockStepButton(
                                  label: '-5',
                                  onPressed: product.stockQuantity > 0
                                      ? () => context.read<ProductBloc>().add(
                                            ProductStockAdjusted(
                                              productId: product.id,
                                              delta: -5,
                                            ),
                                          )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _StockStepButton(
                                  label: '-1',
                                  onPressed: product.stockQuantity > 0
                                      ? () => context.read<ProductBloc>().add(
                                            ProductStockAdjusted(
                                              productId: product.id,
                                              delta: -1,
                                            ),
                                          )
                                      : null,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Column(
                                  children: [
                                    FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        '${product.stockQuantity}',
                                        style: theme.textTheme.titleLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'units',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _StockStepButton(
                                  label: '+1',
                                  filled: true,
                                  onPressed: () => context
                                      .read<ProductBloc>()
                                      .add(
                                        ProductStockAdjusted(
                                          productId: product.id,
                                          delta: 1,
                                        ),
                                      ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _StockStepButton(
                                  label: '+5',
                                  filled: true,
                                  onPressed: () => context
                                      .read<ProductBloc>()
                                      .add(
                                        ProductStockAdjusted(
                                          productId: product.id,
                                          delta: 5,
                                        ),
                                      ),
                                ),
                              ),
                            ],
                          ),
                          if (product.stockStatus != StockStatus.inStock) ...[
                            const SizedBox(height: 14),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.tonalIcon(
                                onPressed: () =>
                                    context.read<ProductBloc>().add(
                                          ProductStockAdjusted(
                                            productId: product.id,
                                            delta: restockDelta,
                                          ),
                                        ),
                                icon: const Icon(Icons.bolt_rounded, size: 18),
                                label: Text(
                                  'Quick Restock to Optimal (+$restockDelta units)',
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  if (product.description.trim().isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Product Notes',
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              product.description,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  // Audit & Metadata Card
                  Card(
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.tag_rounded,
                          label: 'Resource ID',
                          value: product.id,
                          onTap: () => _copyToClipboard(
                            context,
                            'Resource ID',
                            product.id,
                          ),
                        ),
                        const Divider(height: 1),
                        _DetailRow(
                          icon: Icons.notifications_active_outlined,
                          label: 'Low-Stock Alert',
                          value: '≤ ${product.lowStockThreshold} units',
                        ),
                        if (product.createdAt != null) ...[
                          const Divider(height: 1),
                          _DetailRow(
                            icon: Icons.calendar_today_rounded,
                            label: 'Created',
                            value: dateTimeFormat
                                .format(product.createdAt!.toLocal()),
                          ),
                        ],
                        if (product.updatedAt != null) ...[
                          const Divider(height: 1),
                          _DetailRow(
                            icon: Icons.update_rounded,
                            label: 'Last Updated',
                            value: dateTimeFormat
                                .format(product.updatedAt!.toLocal()),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StockStepButton extends StatelessWidget {
  const _StockStepButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 4)),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    if (filled) {
      return FilledButton.tonal(
        style: style,
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      );
    }
    return OutlinedButton(
      style: style,
      onPressed: onPressed,
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.subtitle,
    this.valueColor,
  });

  final String label;
  final String value;
  final String subtitle;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: valueColor,
                ),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (onTap != null) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.copy_rounded,
                size: 14,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
