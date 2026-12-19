import 'package:shared_preferences/shared_preferences.dart';

/// Active backend mode for Shop Pro.
enum DataSourceMode {
  liveApi('Live API'),
  demo('Offline Demo');

  const DataSourceMode(this.label);

  final String label;
}

/// Manages the REST CRUD API endpoint URL (defaults to DummyJSON) and mode toggle.
///
/// Supports both:
/// - **DummyJSON** (`https://dummyjson.com/products`) — default live free CRUD REST API
/// - **Beeceptor** (`https://<id>.free.beeceptor.com/api/products`) — custom stateful endpoint
class ApiConfig {
  ApiConfig(this._prefs);

  static const String _storageKey = 'shoppro_crud_endpoint_url';
  static const String _modeStorageKey = 'shoppro_datasource_mode';

  /// Default live free REST CRUD API (DummyJSON).
  static const String defaultEndpointUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dummyjson.com/products',
  );

  final SharedPreferences _prefs;

  /// Returns the currently active CRUD collection endpoint URL.
  String get endpointUrl {
    final stored = _prefs.getString(_storageKey);
    final raw = (stored != null && stored.trim().isNotEmpty)
        ? stored.trim()
        : defaultEndpointUrl;
    return normalizeUrl(raw);
  }

  /// Whether the active endpoint targets DummyJSON (`dummyjson.com`).
  bool get isDummyJson => endpointUrl.toLowerCase().contains('dummyjson.com');

  /// Current data source mode (defaults to [DataSourceMode.liveApi]).
  DataSourceMode get mode {
    final stored = _prefs.getString(_modeStorageKey);
    if (stored == DataSourceMode.demo.name) return DataSourceMode.demo;
    return DataSourceMode.liveApi;
  }

  bool get isDemoMode => mode == DataSourceMode.demo;

  /// Persists the selected [DataSourceMode].
  Future<void> setMode(DataSourceMode newMode) async {
    await _prefs.setString(_modeStorageKey, newMode.name);
  }

  /// Persists a new REST CRUD endpoint URL and activates Live API mode.
  Future<void> setEndpointUrl(String url) async {
    final normalized = normalizeUrl(url);
    await _prefs.setString(_storageKey, normalized);
    await _prefs.setString(_modeStorageKey, DataSourceMode.liveApi.name);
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
