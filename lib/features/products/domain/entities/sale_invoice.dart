import 'package:equatable/equatable.dart';

/// Supported Myanmar & retail POS payment methods.
enum PaymentMethod {
  cash('Cash'),
  kbzPay('KBZPay'),
  wavePay('WavePay'),
  card('Card');

  const PaymentMethod(this.label);

  final String label;

  static PaymentMethod fromName(String? value) {
    return PaymentMethod.values.firstWhere(
      (m) => m.name == value,
      orElse: () => PaymentMethod.cash,
    );
  }
}

/// Single line item on a POS [SaleInvoice].
class SaleLineItem extends Equatable {
  const SaleLineItem({
    required this.sku,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  });

  factory SaleLineItem.fromJson(Map<String, dynamic> json) {
    return SaleLineItem(
      sku: (json['sku'] ?? '').toString(),
      productName: (json['productName'] ?? '').toString(),
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 0,
    );
  }

  final String sku;
  final String productName;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;

  Map<String, dynamic> toJson() => {
        'sku': sku,
        'productName': productName,
        'unitPrice': unitPrice,
        'quantity': quantity,
      };

  @override
  List<Object?> get props => [sku, productName, unitPrice, quantity];
}

/// Digital POS receipt / invoice created upon checkout.
class SaleInvoice extends Equatable {
  const SaleInvoice({
    required this.invoiceNumber,
    required this.items,
    required this.subtotal,
    required this.discountPercent,
    required this.discountAmount,
    required this.taxAmount,
    required this.grandTotal,
    required this.paymentMethod,
    required this.timestamp,
  });

  factory SaleInvoice.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final parsedItems = rawItems is List
        ? rawItems
            .whereType<Map<dynamic, dynamic>>()
            .map((e) => SaleLineItem.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <SaleLineItem>[];

    return SaleInvoice(
      invoiceNumber: (json['invoiceNumber'] ?? '').toString(),
      items: parsedItems,
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      discountPercent: (json['discountPercent'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: PaymentMethod.fromName(json['paymentMethod']?.toString()),
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now().toUtc(),
    );
  }

  final String invoiceNumber;
  final List<SaleLineItem> items;
  final double subtotal;
  final double discountPercent;
  final double discountAmount;
  final double taxAmount;
  final double grandTotal;
  final PaymentMethod paymentMethod;
  final DateTime timestamp;

  int get totalUnits => items.fold(0, (sum, i) => sum + i.quantity);

  Map<String, dynamic> toJson() => {
        'invoiceNumber': invoiceNumber,
        'items': items.map((i) => i.toJson()).toList(),
        'subtotal': subtotal,
        'discountPercent': discountPercent,
        'discountAmount': discountAmount,
        'taxAmount': taxAmount,
        'grandTotal': grandTotal,
        'paymentMethod': paymentMethod.name,
        'timestamp': timestamp.toUtc().toIso8601String(),
      };

  @override
  List<Object?> get props => [
        invoiceNumber,
        items,
        subtotal,
        discountPercent,
        discountAmount,
        taxAmount,
        grandTotal,
        paymentMethod,
        timestamp,
      ];
}
