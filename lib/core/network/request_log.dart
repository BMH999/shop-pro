import 'package:dio/dio.dart';

typedef RequestSummary = ({
  String method,
  String path,
  int? status,
  int milliseconds,
});

/// In-memory diagnostics for the catalog. Never retain headers or bodies.
class RequestLog extends Interceptor {
  static const _key = 'catalog.timer';
  final _entries = <RequestSummary>[];
  List<RequestSummary> get entries => List.unmodifiable(_entries);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_key] = Stopwatch()..start();
    handler.next(options);
  }

  void _record(RequestOptions options, int? status) {
    final timer = options.extra.remove(_key) as Stopwatch?;
    timer?.stop();
    _entries.insert(0, (
      method: options.method,
      path: options.uri.path,
      status: status,
      milliseconds: timer?.elapsedMilliseconds ?? 0,
    ));
    if (_entries.length > 30) _entries.removeLast();
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _record(response.requestOptions, response.statusCode);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _record(err.requestOptions, err.response?.statusCode);
    handler.next(err);
  }
}
