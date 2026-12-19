import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/sale_invoice.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';

/// ZayMate-style POS Checkout Cart bottom sheet with quick Discount %,
/// Myanmar Payment Methods (Cash / KBZPay / WavePay / Card), and live totals.
class PosCartSheet extends StatefulWidget {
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
  State<PosCartSheet> createState() => _PosCartSheetState();
}

class _PosCartSheetState extends State<PosCartSheet> {
  static const List<double> _discountOptions = [0, 5, 10, 15];

  double _discountPercent = 0;
  PaymentMethod _paymentMethod = PaymentMethod.cash;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);

    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        final lines = state.cartLines;
        final subtotal = state.cartSubtotal;
        final discountAmt = subtotal * (_discountPercent / 100.0);
        final taxable = (subtotal - discountAmt).clamp(0.0, double.infinity);
        final tax = taxable * ProductState.posTaxRate;
        final grandTotal = taxable + tax;

        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: SingleChildScrollView(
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
                        onPressed: () => context
                            .read<ProductBloc>()
                            .add(const CartCleared()),
                        child: const Text('Clear'),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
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
                    constraints: const BoxConstraints(maxHeight: 220),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: lines.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final line = lines[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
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
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${currency.format(line.product.unitPrice)} × ${line.quantity}',
                                      style:
                                          theme.textTheme.labelSmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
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
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                    ),
                                    child: Text(
                                      '${line.quantity}',
                                      style:
                                          theme.textTheme.titleSmall?.copyWith(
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
                                    onPressed: line.quantity <
                                            line.product.stockQuantity
                                        ? () {
                                            context.read<ProductBloc>().add(
                                                  CartItemQuantityChanged(
                                                    productId: line.product.id,
                                                    quantity: line.quantity + 1,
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
                  const SizedBox(height: 12),

                  // Quick Discount Selector
                  Text(
                    'Discount',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: _discountOptions.map((pct) {
                      return ChoiceChip(
                        label: Text('${pct.toStringAsFixed(0)}%'),
                        selected: _discountPercent == pct,
                        onSelected: (_) =>
                            setState(() => _discountPercent = pct),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  // Payment Method Selector (ZayMate Myanmar POS)
                  Text(
                    'Payment Method',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: PaymentMethod.values.map((method) {
                      return ChoiceChip(
                        label: Text(method.label),
                        selected: _paymentMethod == method,
                        onSelected: (_) =>
                            setState(() => _paymentMethod = method),
                      );
                    }).toList(),
                  ),
                  const Divider(height: 22),
                  _SummaryRow(
                    label: 'Subtotal',
                    value: currency.format(subtotal),
                  ),
                  if (discountAmt > 0) ...[
                    const SizedBox(height: 4),
                    _SummaryRow(
                      label:
                          'Discount (${_discountPercent.toStringAsFixed(0)}%)',
                      value: '-${currency.format(discountAmt)}',
                    ),
                  ],
                  const SizedBox(height: 4),
                  _SummaryRow(
                    label: 'Tax (5%)',
                    value: currency.format(tax),
                  ),
                  const SizedBox(height: 8),
                  _SummaryRow(
                    label: 'Total',
                    value: currency.format(grandTotal),
                    isBold: true,
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: state.isSubmitting
                        ? null
                        : () {
                            context.read<ProductBloc>().add(
                                  PosCheckoutRequested(
                                    discountPercent: _discountPercent,
                                    paymentMethod: _paymentMethod,
                                  ),
                                );
                            Navigator.of(context).pop();
                          },
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.check_circle_rounded),
                    label: Text(
                      'Complete Sale • ${currency.format(grandTotal)}',
                    ),
                  ),
                ],
              ],
            ),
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
        Expanded(
          child: Text(
            label,
            style: isBold
                ? theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800)
                : theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
          ),
        ),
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
