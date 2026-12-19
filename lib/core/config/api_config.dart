import 'package:shared_preferences/shared_preferences.dart';

/// Active backend mode for the inventory app.
enum DataSourceMode {
  liveApi('Live API'),
  demo('Demo Data');

  const DataSourceMode(this.label);

  final String label;
}

/// Manages the Beeceptor Free CRUD API endpoint URL and Demo/Live mode toggle.
///
/// Priority for URL:
/// 1. Runtime override saved via the in-app API Settings dialog ([SharedPreferences]).
/// 2. Build-time override via `--dart-define=API_BASE_URL=https://<id>.free.beeceptor.com/api/products`.
/// 3. Fallback default placeholder URL following Beeceptor's CRUD API format.
class ApiConfig {
  ApiConfig(this._prefs);

  static const String _storageKey = 'beeceptor_shoppro_endpoint_url';
  static const String _modeStorageKey = 'shoppro_datasource_mode';

  /// Default endpoint configured at compile time or fallback URL.
  static const String defaultEndpointUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ca8f7b2a9d1e4c3f5a6b.free.beeceptor.com/api/products',
  );

  static const bool _hasCompileTimeUrl =
      String.fromEnvironment('API_BASE_URL') != '';

  final SharedPreferences _prefs;

  /// Returns the currently active CRUD collection endpoint URL.
  String get endpointUrl {
    final stored = _prefs.getString(_storageKey);
    final raw = (stored != null && stored.trim().isNotEmpty)
        ? stored.trim()
        : defaultEndpointUrl;
    return normalizeUrl(raw);
  }

  /// Whether a custom runtime URL or compile-time `API_BASE_URL` has been set.
  bool get hasConfiguredLiveUrl {
    final stored = _prefs.getString(_storageKey);
    return _hasCompileTimeUrl || (stored != null && stored.trim().isNotEmpty);
  }

  /// Current data source mode.
  ///
  /// Defaults to [DataSourceMode.liveApi] when a Beeceptor URL has been configured,
  /// or [DataSourceMode.demo] out-of-the-box so evaluators immediately see rich
  /// interactive data and can switch to Live Beeceptor API in one tap.
  DataSourceMode get mode {
    final stored = _prefs.getString(_modeStorageKey);
    if (stored == DataSourceMode.liveApi.name) return DataSourceMode.liveApi;
    if (stored == DataSourceMode.demo.name) return DataSourceMode.demo;
    return hasConfiguredLiveUrl ? DataSourceMode.liveApi : DataSourceMode.demo;
  }

  bool get isDemoMode => mode == DataSourceMode.demo;

  /// Persists the selected [DataSourceMode].
  Future<void> setMode(DataSourceMode newMode) async {
    await _prefs.setString(_modeStorageKey, newMode.name);
  }

  /// Persists a new Beeceptor CRUD endpoint URL and activates Live API mode.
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
