import 'dart:convert';
import 'dart:typed_data';

import 'package:crud_api_integration/core/network/request_log.dart';
import 'package:crud_api_integration/core/theme/app_theme.dart';
import 'package:crud_api_integration/features/products/data/datasources/product_remote_datasource.dart';
import 'package:crud_api_integration/features/products/data/repositories/dummy_json_session.dart';
import 'package:crud_api_integration/features/products/domain/entities/product_entity.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_bloc.dart';
import 'package:crud_api_integration/features/products/presentation/bloc/product_event.dart';
import 'package:crud_api_integration/features/products/presentation/catalog/catalog_page.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Keep the real Dio interceptors, serializer, repository and BLoC under test.
class _Server implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  bool reject = false;
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final payload = options.data as Map? ?? {};
    final body = switch ((options.method, options.uri.path)) {
      ('GET', '/products') => {
        'products': [
          {'id': 1, 'title': 'Desk', 'sku': 'D1', 'stock': 2, 'price': 20},
        ],
      },
      ('POST', '/products/add') => {'id': 195, 'title': payload['title']},
      ('PUT', '/products/1') => {'id': 1, 'title': payload['title']},
      ('DELETE', '/products/1') => {'id': 1, 'isDeleted': true},
      _ => throw StateError('Unexpected request: ${options.uri}'),
    };
    return ResponseBody.fromString(
      jsonEncode(body),
      reject
          ? 500
          : options.method == 'POST'
          ? 201
          : 200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Server server;
  late RequestLog log;
  late ProductBloc bloc;
  late DummyJsonSession repo;
  setUp(() async {
    server = _Server();
    log = RequestLog();
    final dio = Dio()
      ..httpClientAdapter = server
      ..interceptors.add(log);
    repo = DummyJsonSession(ProductApi(dio));
  });

  Future<void> open(WidgetTester t) async {
    bloc = ProductBloc(repo)..add(const ProductsFetched());
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BlocProvider<ProductBloc>(
          create: (_) => bloc,
          child: CatalogPage(log: log),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets(
    'BLoC catalog sends GET, POST, PUT, DELETE and retains session changes',
    (t) async {
      await open(t);
      Future<void> tap(Finder f) async {
        await t.tap(f);
        await t.pumpAndSettle();
      }

      expect(find.text('Desk'), findsOneWidget);
      await tap(find.text('New product'));
      await tap(find.text('Save'));
      expect(find.text('Enter a name'), findsOneWidget);
      final fields = find.byType(TextFormField);
      for (final entry in ['Lamp', 'L1', '15.75', '4'].asMap().entries) {
        await t.enterText(fields.at(entry.key), entry.value);
      }
      await tap(find.text('Save'));
      expect(find.text('Lamp'), findsOneWidget);
      expect(server.requests.last.data['price'], 15.75);
      await tap(find.byTooltip('Edit Desk'));
      await t.enterText(fields.first, 'Oak desk');
      await tap(find.text('Save'));
      expect(find.text('Oak desk'), findsOneWidget);
      expect(server.requests.last.data['title'], 'Oak desk');
      await tap(find.byTooltip('Delete Oak desk'));
      await tap(find.text('Delete'));
      expect(find.text('Oak desk'), findsNothing);
      await tap(find.byTooltip('Refresh'));
      expect(find.text('Desk'), findsNothing);
      expect(find.text('Lamp'), findsOneWidget);
      expect(server.requests.map((r) => r.method), [
        'GET',
        'POST',
        'PUT',
        'DELETE',
        'GET',
      ]);
      await tap(find.byTooltip('API requests'));
      await t.drag(find.text('API requests'), const Offset(0, -280));
      await t.pumpAndSettle();
      expect(find.text('POST /products/add'), findsOneWidget);
      expect(find.text('201'), findsOneWidget);
    },
  );

  testWidgets('phone delete rolls back on 500 and allows a retry', (t) async {
    t.view.physicalSize = const Size(320, 600);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await open(t);
    server.reject = true;
    await t.tap(find.byTooltip('Actions for Desk'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(find.text('Desk'), findsOneWidget);
    expect(bloc.state.isSubmitting, isFalse);
    expect(bloc.state.feedback?.isError, isTrue);
    expect(log.entries.first.status, 500);
    server.reject = false;
    await t.tap(find.byTooltip('Actions for Desk'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    await t.tap(find.text('Delete'));
    await t.pumpAndSettle();
    expect(bloc.state.products, isEmpty);
  });

  test(
    'repeated fake IDs remain distinct and local rows never target server IDs',
    () async {
      const params = ProductInput(
        name: 'Desk',
        sku: 'ABC',
        unitPrice: 10,
        stockQuantity: 3,
      );
      final a = await repo.createProduct(params);
      final b = await repo.createProduct(params);
      expect(a.id, isNot(b.id));
      await repo.updateProduct(
        a.withFields(
          const ProductInput(
            name: 'Edited',
            sku: 'ABC',
            unitPrice: 10,
            stockQuantity: 3,
          ),
        ),
      );
      await repo.deleteProduct(b.id);
      expect((await repo.getProducts()).first.fields.name, 'Edited');
      expect(server.requests.map((r) => r.method), ['POST', 'POST', 'GET']);
    },
  );
}
