import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';

/// Quick POS Checkout Cart bottom sheet with live subtotal/tax calculation
/// and automatic stock deduction on sale completion.
class PosCartSheet extends StatelessWidget {
  const PosCartSheet({super.key});

  static Future<void> show(BuildContext context) {
    final bloc = context.read<ProductBloc>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const PosCartSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);

    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        final lines = state.cartLines;

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.point_of_sale_rounded,
                    color: AppColors.red,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'POS Checkout',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (lines.isNotEmpty)
                    TextButton(
                      onPressed: () =>
                          context.read<ProductBloc>().add(const CartCleared()),
                      child: const Text('Clear'),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (lines.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      Icon(
                        Icons.shopping_cart_outlined,
                        size: 48,
                        color: AppColors.red.withValues(alpha: 0.4),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Your POS cart is empty',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap the cart icon on any product to start a quick sale.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 280),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: lines.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final line = lines[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${currency.format(line.product.unitPrice)} × ${line.quantity}',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  padding: EdgeInsets.zero,
                                  iconSize: 16,
                                  onPressed: () {
                                    context.read<ProductBloc>().add(
                                          CartItemQuantityChanged(
                                            productId: line.product.id,
                                            quantity: line.quantity - 1,
                                          ),
                                        );
                                  },
                                  icon: const Icon(Icons.remove_rounded),
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 6),
                                  child: Text(
                                    '${line.quantity}',
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                  padding: EdgeInsets.zero,
                                  iconSize: 16,
                                  onPressed:
                                      line.quantity < line.product.stockQuantity
                                          ? () {
                                              context.read<ProductBloc>().add(
                                                    CartItemQuantityChanged(
                                                      productId:
                                                          line.product.id,
                                                      quantity:
                                                          line.quantity + 1,
                                                    ),
                                                  );
                                            }
                                          : null,
                                  icon: const Icon(Icons.add_rounded),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const Divider(height: 20),
                _SummaryRow(
                  label: 'Subtotal',
                  value: currency.format(state.cartSubtotal),
                ),
                const SizedBox(height: 6),
                _SummaryRow(
                  label: 'Tax (5%)',
                  value: currency.format(state.cartTax),
                ),
                const SizedBox(height: 8),
                _SummaryRow(
                  label: 'Total',
                  value: currency.format(state.cartGrandTotal),
                  isBold: true,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: state.isSubmitting
                      ? null
                      : () {
                          context
                              .read<ProductBloc>()
                              .add(const PosCheckoutRequested());
                          Navigator.of(context).pop();
                        },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: const Icon(Icons.check_circle_rounded),
                  label: Text(
                    'Complete Sale • ${currency.format(state.cartGrandTotal)}',
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.isBold = false,
  });

  final String label;
  final String value;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          label,
          style: isBold
              ? theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800)
              : theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
        ),
        const Spacer(),
        Text(
          value,
          style: isBold
              ? theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppColors.red,
                )
              : theme.textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
