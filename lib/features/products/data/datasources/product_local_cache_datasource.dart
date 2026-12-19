import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/sale_invoice.dart';
import '../../domain/entities/stock_activity.dart';
import '../models/product_model.dart';

/// Local persistence layer for Offline-First product caching, Invoices & Audit Logs.
class ProductLocalCacheDataSource {
  ProductLocalCacheDataSource(this._prefs);

  static const String _productsKey = 'shoppro_cached_products_v1';
  static const String _activitiesKey = 'shoppro_stock_activities_v1';
  static const String _invoicesKey = 'shoppro_sale_invoices_v1';
  static const int _maxActivities = 40;
  static const int _maxInvoices = 30;

  final SharedPreferences _prefs;

  /// Saves the latest fetched product list for offline resilience.
  Future<void> cacheProducts(List<ProductModel> products) async {
    final encoded = jsonEncode(
      products
          .map(
            (p) => {
              ...p.toUpdateJson(),
              'id': p.id,
              'thumbnail': p.thumbnailUrl,
              'rating': p.rating,
              'createdAt': p.createdAt?.toUtc().toIso8601String(),
            },
          )
          .toList(),
    );
    await _prefs.setString(_productsKey, encoded);
  }

  /// Reads cached products if available.
  List<ProductModel> getCachedProducts() {
    final raw = _prefs.getString(_productsKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Reads persisted stock movement & audit log entries.
  List<StockActivity> getActivities() {
    final raw = _prefs.getString(_activitiesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => StockActivity.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Persists the updated audit log (capped to [_maxActivities]).
  Future<void> saveActivities(List<StockActivity> activities) async {
    final trimmed = activities.take(_maxActivities).toList();
    final encoded = jsonEncode(trimmed.map((a) => a.toJson()).toList());
    await _prefs.setString(_activitiesKey, encoded);
  }

  /// Reads persisted POS sale invoices.
  List<SaleInvoice> getInvoices() {
    final raw = _prefs.getString(_invoicesKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map<dynamic, dynamic>>()
          .map((e) => SaleInvoice.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Persists POS sale invoices (capped to [_maxInvoices]).
  Future<void> saveInvoices(List<SaleInvoice> invoices) async {
    final trimmed = invoices.take(_maxInvoices).toList();
    final encoded = jsonEncode(trimmed.map((i) => i.toJson()).toList());
    await _prefs.setString(_invoicesKey, encoded);
  }
}
