import 'package:equatable/equatable.dart';

/// Category of an inventory audit trail event.
enum ActivityType {
  sale('POS Sale'),
  restock('Restock'),
  adjustment('Stock Adjust'),
  created('Created'),
  updated('Updated'),
  deleted('Deleted');

  const ActivityType(this.label);

  final String label;

  static ActivityType fromName(String? value) {
    return ActivityType.values.firstWhere(
      (t) => t.name == value,
      orElse: () => ActivityType.adjustment,
    );
  }
}

/// Immutable stock movement / audit log entry.
class StockActivity extends Equatable {
  const StockActivity({
    required this.id,
    required this.sku,
    required this.productName,
    required this.type,
    required this.delta,
    required this.timestamp,
    this.note = '',
  });

  factory StockActivity.fromJson(Map<String, dynamic> json) {
    return StockActivity(
      id: (json['id'] ?? '').toString(),
      sku: (json['sku'] ?? '').toString(),
      productName: (json['productName'] ?? '').toString(),
      type: ActivityType.fromName(json['type']?.toString()),
      delta: (json['delta'] as num?)?.toInt() ?? 0,
      timestamp: DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now().toUtc(),
      note: (json['note'] ?? '').toString(),
    );
  }

  final String id;
  final String sku;
  final String productName;
  final ActivityType type;
  final int delta;
  final DateTime timestamp;
  final String note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'sku': sku,
        'productName': productName,
        'type': type.name,
        'delta': delta,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'note': note,
      };

  @override
  List<Object?> get props => [id, sku, productName, type, delta, timestamp, note];
}
