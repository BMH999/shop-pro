import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/network/request_log.dart';
import 'core/theme/app_theme.dart';
import 'features/products/data/datasources/product_remote_datasource.dart';
import 'features/products/data/repositories/dummy_json_session.dart';
import 'features/products/presentation/bloc/product_bloc.dart';
import 'features/products/presentation/bloc/product_event.dart';
import 'features/products/presentation/catalog/catalog_page.dart';

void main() {
  final log = RequestLog();
  const timeout = Duration(seconds: 15);
  final dio = Dio(
    BaseOptions(
      connectTimeout: timeout,
      receiveTimeout: timeout,
      sendTimeout: timeout,
    ),
  )..interceptors.add(log);
  final repository = DummyJsonSession(ProductApi(dio));

  runApp(
    MaterialApp(
      title: 'Shop Pro',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: BlocProvider(
        create: (_) => ProductBloc(repository)..add(const ProductsFetched()),
        child: CatalogPage(log: log),
      ),
    ),
  );
}
