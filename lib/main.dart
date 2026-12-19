import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/bloc/app_bloc_observer.dart';
import 'core/config/api_config.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'features/products/presentation/bloc/product_bloc.dart';
import 'features/products/presentation/bloc/product_event.dart';
import 'features/products/presentation/pages/product_list_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = AppBlocObserver();
  await initServiceLocator();
  runApp(const ShopProInventoryApp());
}

class ShopProInventoryApp extends StatelessWidget {
  const ShopProInventoryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopPro Inventory — POS & Stock CRUD',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: BlocProvider<ProductBloc>(
        create: (_) => sl<ProductBloc>()..add(const ProductsFetched()),
        child: ProductListPage(apiConfig: sl<ApiConfig>()),
      ),
    );
  }
}
