import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/bloc/app_bloc_observer.dart';
import 'core/config/api_config.dart';
import 'core/di/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/products/presentation/bloc/product_bloc.dart';
import 'features/splash/presentation/pages/splash_page.dart';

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
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>(create: (_) => sl<ThemeCubit>()),
        BlocProvider<ProductBloc>(create: (_) => sl<ProductBloc>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp(
            title: 'ShopPro Inventory — POS & Stock CRUD',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: themeMode,
            home: SplashPage(apiConfig: sl<ApiConfig>()),
          );
        },
      ),
    );
  }
}
