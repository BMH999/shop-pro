import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../products/presentation/bloc/product_bloc.dart';
import '../../../products/presentation/bloc/product_state.dart';
import '../../../products/presentation/pages/inventory_analytics_page.dart';
import '../../../products/presentation/pages/product_list_page.dart';
import '../../../products/presentation/pages/product_search_page.dart';
import '../../../products/presentation/pages/settings_page.dart';

/// Main 4-tab navigation shell for Shop Pro:
/// 1. Inventory (Catalog & CRUD)
/// 2. Search (Smart Search & Presets)
/// 3. Analytics (Valuation, Category Breakdown & Restock Center)
/// 4. Settings (Data Source Mode, Beeceptor API, Theme & CSV Export)
class MainShellPage extends StatefulWidget {
  const MainShellPage({super.key, required this.apiConfig});

  final ApiConfig apiConfig;

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  int _currentIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      ProductListPage(apiConfig: widget.apiConfig),
      const ProductSearchPage(),
      const InventoryAnalyticsPage(),
      SettingsPage(apiConfig: widget.apiConfig),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<ProductBloc, ProductState>(
      buildWhen: (prev, curr) =>
          prev.lowStockCount != curr.lowStockCount ||
          prev.outOfStockCount != curr.outOfStockCount,
      builder: (context, state) {
        final alertCount = state.lowStockCount + state.outOfStockCount;

        return Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: KeyedSubtree(
              key: ValueKey(_currentIndex),
              child: _pages[_currentIndex],
            ),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.border,
                ),
              ),
            ),
            child: NavigationBar(
              selectedIndex: _currentIndex,
              backgroundColor: isDark ? AppColors.darkSurface : AppColors.white,
              surfaceTintColor: Colors.transparent,
              indicatorColor: AppColors.red.withValues(alpha: 0.14),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (index) {
                setState(() => _currentIndex = index);
              },
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  selectedIcon: Icon(
                    Icons.inventory_2_rounded,
                    color: AppColors.red,
                  ),
                  label: 'Inventory',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.search_rounded),
                  selectedIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.red,
                  ),
                  label: 'Search',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: alertCount > 0,
                    backgroundColor: AppColors.red,
                    label: Text('$alertCount'),
                    child: const Icon(Icons.insights_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: alertCount > 0,
                    backgroundColor: AppColors.red,
                    label: Text('$alertCount'),
                    child: const Icon(
                      Icons.insights_rounded,
                      color: AppColors.red,
                    ),
                  ),
                  label: 'Analytics',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.tune_rounded),
                  selectedIcon: Icon(
                    Icons.tune_rounded,
                    color: AppColors.red,
                  ),
                  label: 'Settings',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
