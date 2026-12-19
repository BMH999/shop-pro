import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/product_badges.dart';
import '../widgets/product_form_sheet.dart';

/// Detailed inventory & pricing breakdown for a single [ProductEntity].
class ProductDetailPage extends StatelessWidget {
  const ProductDetailPage({super.key, required this.productId});

  final String productId;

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

        return Scaffold(
          appBar: AppBar(
            title: Text(product.sku),
            actions: [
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
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StockStatusBadge(status: product.stockStatus),
                  ProductCategoryBadge(category: product.category),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                product.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      label: 'Selling Price',
                      value: currency.format(product.unitPrice),
                      valueColor: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: 'Unit Cost',
                      value: currency.format(product.costPrice),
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
                      value: '${product.profitMarginPercent.toStringAsFixed(1)}%',
                      valueColor: const Color(0xFF15803D),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _MetricCard(
                      label: 'Stock Value',
                      value: currency.format(product.inventoryRetailValue),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Stock Adjustment (PATCH)',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          OutlinedButton(
                            onPressed: product.stockQuantity > 0
                                ? () => context.read<ProductBloc>().add(
                                      ProductStockAdjusted(
                                        productId: product.id,
                                        delta: -5,
                                      ),
                                    )
                                : null,
                            child: const Text('-5'),
                          ),
                          OutlinedButton(
                            onPressed: product.stockQuantity > 0
                                ? () => context.read<ProductBloc>().add(
                                      ProductStockAdjusted(
                                        productId: product.id,
                                        delta: -1,
                                      ),
                                    )
                                : null,
                            child: const Text('-1'),
                          ),
                          Column(
                            children: [
                              Text(
                                '${product.stockQuantity}',
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'in stock',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          FilledButton.tonal(
                            onPressed: () => context.read<ProductBloc>().add(
                                  ProductStockAdjusted(
                                    productId: product.id,
                                    delta: 1,
                                  ),
                                ),
                            child: const Text('+1'),
                          ),
                          FilledButton.tonal(
                            onPressed: () => context.read<ProductBloc>().add(
                                  ProductStockAdjusted(
                                    productId: product.id,
                                    delta: 5,
                                  ),
                                ),
                            child: const Text('+5'),
                          ),
                        ],
                      ),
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
                          'Notes / Description',
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(product.description,
                            style: theme.textTheme.bodyLarge),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Card(
                child: Column(
                  children: [
                    _DetailRow(
                      icon: Icons.qr_code_rounded,
                      label: 'SKU',
                      value: product.sku,
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.tag_rounded,
                      label: 'Resource ID',
                      value: product.id,
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.local_shipping_outlined,
                      label: 'Supplier',
                      value: product.supplier.trim().isEmpty
                          ? 'Not specified'
                          : product.supplier,
                    ),
                    const Divider(height: 1),
                    _DetailRow(
                      icon: Icons.notifications_active_outlined,
                      label: 'Low-Stock Alert Threshold',
                      value: '${product.lowStockThreshold} units',
                    ),
                    if (product.updatedAt != null) ...[
                      const Divider(height: 1),
                      _DetailRow(
                        icon: Icons.update_rounded,
                        label: 'Last Updated',
                        value:
                            dateTimeFormat.format(product.updatedAt!.toLocal()),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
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
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: valueColor,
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
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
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
        ],
      ),
    );
  }
}
