import 'package:shared_preferences/shared_preferences.dart';

/// Manages the Beeceptor Free CRUD API endpoint URL for ShopPro Inventory.
///
/// Priority order:
/// 1. Runtime override saved via the in-app API Settings dialog ([SharedPreferences]).
/// 2. Build-time override via `--dart-define=API_BASE_URL=https://<id>.free.beeceptor.com/api/products`.
/// 3. Fallback default placeholder URL following Beeceptor's CRUD API format.
class ApiConfig {
  ApiConfig(this._prefs);

  static const String _storageKey = 'beeceptor_shoppro_endpoint_url';

  /// Default endpoint configured at compile time or fallback URL.
  ///
  /// Create a free instant CRUD API at https://beeceptor.com/crud-api/
  /// with resource `/api/products` and pass it with:
  /// `flutter run --dart-define=API_BASE_URL=https://<your-id>.free.beeceptor.com/api/products`
  static const String defaultEndpointUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ca8f7b2a9d1e4c3f5a6b.free.beeceptor.com/api/products',
  );

  final SharedPreferences _prefs;

  /// Returns the currently active CRUD collection endpoint URL
  /// (normalized without a trailing slash).
  String get endpointUrl {
    final stored = _prefs.getString(_storageKey);
    final raw = (stored != null && stored.trim().isNotEmpty)
        ? stored.trim()
        : defaultEndpointUrl;
    return normalizeUrl(raw);
  }

  /// Whether the user has explicitly configured a custom runtime URL.
  bool get hasCustomUrl {
    final stored = _prefs.getString(_storageKey);
    return stored != null && stored.trim().isNotEmpty;
  }

  /// Persists a new Beeceptor CRUD endpoint URL.
  Future<void> setEndpointUrl(String url) async {
    final normalized = normalizeUrl(url);
    await _prefs.setString(_storageKey, normalized);
  }

  /// Clears any runtime override and reverts to [defaultEndpointUrl].
  Future<void> resetEndpointUrl() async {
    await _prefs.remove(_storageKey);
  }

  /// Validates that [url] is a well-formed HTTP/HTTPS URL.
  static bool isValidUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return false;
    return (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  /// Removes trailing slashes for consistent path concatenation.
  static String normalizeUrl(String url) {
    var trimmed = url.trim();
    while (trimmed.endsWith('/')) {
      trimmed = trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }
}
