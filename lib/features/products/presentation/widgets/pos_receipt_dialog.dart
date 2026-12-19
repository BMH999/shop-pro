import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/sale_invoice.dart';

/// ZayMate-inspired Digital Payment Slip / POS Invoice Receipt dialog.
class PosReceiptDialog extends StatelessWidget {
  const PosReceiptDialog({super.key, required this.invoice});

  final SaleInvoice invoice;

  static Future<void> show(BuildContext context, SaleInvoice invoice) {
    return showDialog<void>(
      context: context,
      builder: (_) => PosReceiptDialog(invoice: invoice),
    );
  }

  String _formatPlainReceipt() {
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
    final time = DateFormat('MMM d, y • h:mm a')
        .format(invoice.timestamp.toLocal());
    final buf = StringBuffer()
      ..writeln('=== SHOP PRO RECEIPT ===')
      ..writeln('Invoice: ${invoice.invoiceNumber}')
      ..writeln('Date: $time')
      ..writeln('Payment: ${invoice.paymentMethod.label}')
      ..writeln('------------------------');
    for (final item in invoice.items) {
      buf.writeln(
        '${item.productName} (${item.quantity}x)  ${currency.format(item.lineTotal)}',
      );
    }
    buf
      ..writeln('------------------------')
      ..writeln('Subtotal: ${currency.format(invoice.subtotal)}');
    if (invoice.discountAmount > 0) {
      buf.writeln(
        'Discount (${invoice.discountPercent.toStringAsFixed(0)}%): -${currency.format(invoice.discountAmount)}',
      );
    }
    buf
      ..writeln('Tax (5%): ${currency.format(invoice.taxAmount)}')
      ..writeln('TOTAL: ${currency.format(invoice.grandTotal)}');
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currency = NumberFormat.currency(symbol: r'$', decimalDigits: 2);
    final time = DateFormat('MMM d, y • h:mm a')
        .format(invoice.timestamp.toLocal());

    return AlertDialog(
      contentPadding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.redTint,
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.red,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Shop Pro',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${invoice.invoiceNumber} • ${invoice.paymentMethod.label}',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: AppColors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                time,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Divider(height: 22),
              ...invoice.items.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          '${item.productName} ×${item.quantity}',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        currency.format(item.lineTotal),
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Divider(height: 20),
              _ReceiptLine(
                label: 'Subtotal',
                value: currency.format(invoice.subtotal),
              ),
              if (invoice.discountAmount > 0) ...[
                const SizedBox(height: 4),
                _ReceiptLine(
                  label:
                      'Discount (${invoice.discountPercent.toStringAsFixed(0)}%)',
                  value: '-${currency.format(invoice.discountAmount)}',
                  highlight: true,
                ),
              ],
              const SizedBox(height: 4),
              _ReceiptLine(
                label: 'Tax (5%)',
                value: currency.format(invoice.taxAmount),
              ),
              const SizedBox(height: 8),
              _ReceiptLine(
                label: 'TOTAL',
                value: currency.format(invoice.grandTotal),
                isTotal: true,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: _formatPlainReceipt()));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                const SnackBar(
                  content: Text('Receipt copied to clipboard'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          },
          icon: const Icon(Icons.copy_rounded, size: 16),
          label: const Text('Copy'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
      ],
    );
  }
}

class _ReceiptLine extends StatelessWidget {
  const _ReceiptLine({
    required this.label,
    required this.value,
    this.isTotal = false,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool isTotal;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: isTotal
                ? theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w900)
                : theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
          ),
        ),
        Text(
          value,
          style: isTotal
              ? theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: AppColors.red,
                )
              : theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: highlight ? AppColors.red : null,
                ),
        ),
      ],
    );
  }
}
