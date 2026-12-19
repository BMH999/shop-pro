import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/api_settings_dialog.dart';
import '../widgets/inventory_skeleton_loader.dart';
import '../widgets/inventory_summary_header.dart';
import '../widgets/product_card.dart';
import '../widgets/product_form_sheet.dart';
import 'product_detail_page.dart';

/// Main ShopPro Inventory dashboard with pull-to-refresh, infinite-scroll
/// pagination, skeleton loading, undo delete, CSV export, and dark mode toggle.
class ProductListPage extends StatefulWidget {
  const ProductListPage({
    super.key,
    required this.apiConfig,
  });

  final ApiConfig apiConfig;

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 220) {
      final bloc = context.read<ProductBloc>();
      if (bloc.state.hasMore && !bloc.state.isLoadingMore) {
        bloc.add(const ProductsLoadMoreRequested());
      }
    }
  }

  Future<void> _handleRefresh() async {
    final completer = Completer<void>();
    context.read<ProductBloc>().add(ProductsRefreshed(completer: completer));
    return completer.future.timeout(
      const Duration(seconds: 15),
      onTimeout: () {},
    );
  }

  Future<void> _openCreateSheet() async {
    final result = await ProductFormSheet.show(context);
    if (result != null && mounted) {
      context.read<ProductBloc>().add(ProductCreated(result.toCreateParams()));
    }
  }

  Future<void> _openEditSheet(ProductEntity product) async {
    final result =
        await ProductFormSheet.show(context, initialProduct: product);
    if (result != null && mounted) {
      context.read<ProductBloc>().add(ProductUpdated(result.applyTo(product)));
    }
  }

  Future<bool> _confirmDelete(ProductEntity product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text(
          'Delete "${product.name}" (${product.sku})? You can still undo right after.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _openApiSettings(DataSourceMode currentMode) async {
    await ApiSettingsDialog.show(
      context,
      currentUrl: widget.apiConfig.endpointUrl,
      currentMode: currentMode,
      onSaveLiveUrl: (newUrl) {
        context.read<ProductBloc>().add(ApiEndpointUpdated(newUrl));
      },
      onSwitchMode: (mode) {
        context.read<ProductBloc>().add(DataSourceModeChanged(mode));
      },
      onResetDemoData: () {
        context.read<ProductBloc>().add(const DemoDataReset());
      },
    );
  }

  Future<void> _exportCsvToClipboard(List<ProductEntity> items) async {
    final buffer = StringBuffer(
      'SKU,Name,Category,UnitPrice,CostPrice,Margin%,Stock,Status,Supplier\n',
    );
    for (final p in items) {
      final safeName = p.name.replaceAll('"', '""');
      final safeSupplier = p.supplier.replaceAll('"', '""');
      buffer.writeln(
        '${p.sku},"$safeName",${p.category.label},${p.unitPrice.toStringAsFixed(2)},${p.costPrice.toStringAsFixed(2)},${p.profitMarginPercent.toStringAsFixed(1)}%,${p.stockQuantity},${p.stockStatus.label},"$safeSupplier"',
      );
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Exported ${items.length} products as CSV to clipboard'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeCubit = context.read<ThemeCubit?>();

    return BlocConsumer<ProductBloc, ProductState>(
      listenWhen: (previous, current) =>
          previous.feedback != current.feedback && current.feedback != null,
      listener: (context, state) {
        final feedback = state.feedback;
        if (feedback == null) return;

        final undoProduct = feedback.undoProduct;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(feedback.message),
              behavior: SnackBarBehavior.floating,
              backgroundColor:
                  feedback.isError ? theme.colorScheme.error : null,
              action: undoProduct != null
                  ? SnackBarAction(
                      label: 'UNDO',
                      onPressed: () {
                        context
                            .read<ProductBloc>()
                            .add(ProductDeleteUndone(undoProduct));
                      },
                    )
                  : null,
            ),
          );

        context.read<ProductBloc>().add(const ProductFeedbackCleared());
      },
      builder: (context, state) {
        final allFiltered = state.filteredProducts;
        final visibleItems = state.paginatedProducts;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    'assets/icon/app_icon.png',
                    width: 30,
                    height: 30,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      width: 30,
                      height: 30,
                      color: theme.colorScheme.primary,
                      child: Icon(
                        Icons.inventory_2_rounded,
                        size: 18,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ShopPro Inventory', overflow: TextOverflow.ellipsis),
                      Text(
                        'SME POS & Stock Manager',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: _DataModePill(
                  mode: state.dataSourceMode,
                  onTap: () => _openApiSettings(state.dataSourceMode),
                ),
              ),
              if (themeCubit != null)
                IconButton(
                  tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
                  icon: Icon(
                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  ),
                  onPressed: () => themeCubit.toggleTheme(
                    MediaQuery.platformBrightnessOf(context),
                  ),
                ),
              PopupMenuButton<String>(
                tooltip: 'Sort & Export',
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (value) {
                  if (value == 'export_csv') {
                    _exportCsvToClipboard(allFiltered);
                    return;
                  }
                  if (value == 'refresh') {
                    context.read<ProductBloc>().add(const ProductsRefreshed());
                    return;
                  }
                  final sort = ProductSortOption.values.firstWhere(
                    (o) => o.name == value,
                    orElse: () => state.sortOption,
                  );
                  context.read<ProductBloc>().add(ProductsSortChanged(sort));
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    enabled: false,
                    child: Text(
                      'SORT INVENTORY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  ...ProductSortOption.values.map(
                    (option) => PopupMenuItem(
                      value: option.name,
                      child: Row(
                        children: [
                          Icon(
                            state.sortOption == option
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(option.label),
                        ],
                      ),
                    ),
                  ),
                  const PopupMenuDivider(),
                  PopupMenuItem(
                    value: 'export_csv',
                    enabled: allFiltered.isNotEmpty,
                    child: const Row(
                      children: [
                        Icon(Icons.download_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Export CSV (Clipboard)'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'refresh',
                    child: Row(
                      children: [
                        Icon(Icons.refresh_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Refresh Now'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            bottom: state.isSubmitting
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(3),
                    child: LinearProgressIndicator(minHeight: 3),
                  )
                : null,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: state.isSubmitting ? null : _openCreateSheet,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Product'),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      child: Column(
                        children: [
                          InventorySummaryHeader(
                            totalSkus: state.totalSkus,
                            inStockCount: state.inStockCount,
                            lowStockCount: state.lowStockCount,
                            outOfStockCount: state.outOfStockCount,
                            totalInventoryValue: state.totalInventoryValue,
                            totalUnitsOnHand: state.totalUnitsOnHand,
                            selectedFilter: state.stockFilter,
                            onFilterSelected: (status) {
                              context
                                  .read<ProductBloc>()
                                  .add(ProductsStockFilterChanged(status));
                            },
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _searchController,
                            decoration: InputDecoration(
                              hintText: 'Search by product name, SKU, supplier...',
                              prefixIcon: const Icon(Icons.search_rounded),
                              suffixIcon: state.searchQuery.isNotEmpty
                                  ? IconButton(
                                      tooltip: 'Clear search',
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _searchController.clear();
                                        context.read<ProductBloc>().add(
                                              const ProductsSearchChanged(''),
                                            );
                                      },
                                    )
                                  : null,
                            ),
                            onChanged: (value) {
                              context
                                  .read<ProductBloc>()
                                  .add(ProductsSearchChanged(value));
                            },
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: [
                                ...ProductCategory.values.map((category) {
                                  final selected =
                                      state.categoryFilter == category;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: FilterChip(
                                      label: Text(category.label),
                                      selected: selected,
                                      onSelected: (_) {
                                        context.read<ProductBloc>().add(
                                              ProductsCategoryFilterChanged(
                                                selected ? null : category,
                                              ),
                                            );
                                      },
                                    ),
                                  );
                                }),
                                if (state.hasActiveFilters)
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.filter_alt_off_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Clear Filters'),
                                    onPressed: () {
                                      _searchController.clear();
                                      context
                                          .read<ProductBloc>()
                                          .add(const ProductsFiltersCleared());
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _buildBody(
                        context,
                        state,
                        allFiltered,
                        visibleItems,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    ProductState state,
    List<ProductEntity> allFiltered,
    List<ProductEntity> visibleItems,
  ) {
    if (state.status == ProductListStatus.initial ||
        state.status == ProductListStatus.loading) {
      return const InventorySkeletonLoader();
    }

    if (state.status == ProductListStatus.failure) {
      return _ErrorStateView(
        message: state.errorMessage ?? 'Unable to load inventory.',
        isConfigIssue: state.errorType == ApiErrorType.endpointNotConfigured,
        onRetry: () => context.read<ProductBloc>().add(const ProductsFetched()),
        onConfigureApi: () => _openApiSettings(state.dataSourceMode),
        onTryDemoMode: () => context
            .read<ProductBloc>()
            .add(const DataSourceModeChanged(DataSourceMode.demo)),
      );
    }

    if (allFiltered.isEmpty) {
      return RefreshIndicator(
        onRefresh: _handleRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(32),
          children: [
            const SizedBox(height: 32),
            Icon(
              state.hasActiveFilters
                  ? Icons.search_off_rounded
                  : Icons.storefront_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              state.hasActiveFilters
                  ? 'No matching products'
                  : 'Your inventory is empty',
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              state.hasActiveFilters
                  ? 'Try adjusting your search query or filters.'
                  : 'Add a product manually or load sample retail POS items to test right away.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
            if (!state.hasActiveFilters) ...[
              const SizedBox(height: 20),
              Center(
                child: OutlinedButton.icon(
                  onPressed: state.isSubmitting
                      ? null
                      : () => context
                          .read<ProductBloc>()
                          .add(const DemoProductsSeeded()),
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Load 3 Sample Products'),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        itemCount: visibleItems.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == visibleItems.length) {
            return _PaginationFooter(
              visibleCount: visibleItems.length,
              totalCount: allFiltered.length,
              hasMore: state.hasMore,
              isLoadingMore: state.isLoadingMore,
              onLoadMore: () => context
                  .read<ProductBloc>()
                  .add(const ProductsLoadMoreRequested()),
            );
          }

          final product = visibleItems[index];
          return Dismissible(
            key: ValueKey('product_${product.id}'),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                Icons.delete_outline_rounded,
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
            confirmDismiss: (_) => _confirmDelete(product),
            onDismissed: (_) {
              context.read<ProductBloc>().add(ProductDeleted(product.id));
            },
            child: ProductCard(
              product: product,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BlocProvider.value(
                      value: context.read<ProductBloc>(),
                      child: ProductDetailPage(productId: product.id),
                    ),
                  ),
                );
              },
              onIncrementStock: () {
                context.read<ProductBloc>().add(
                      ProductStockAdjusted(productId: product.id, delta: 1),
                    );
              },
              onDecrementStock: () {
                context.read<ProductBloc>().add(
                      ProductStockAdjusted(productId: product.id, delta: -1),
                    );
              },
              onEdit: () => _openEditSheet(product),
              onDelete: () async {
                final confirmed = await _confirmDelete(product);
                if (confirmed && context.mounted) {
                  context.read<ProductBloc>().add(ProductDeleted(product.id));
                }
              },
            ),
          );
        },
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter({
    required this.visibleCount,
    required this.totalCount,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
  });

  final int visibleCount;
  final int totalCount;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          if (isLoadingMore)
            const Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            )
          else if (hasMore)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton.icon(
                onPressed: onLoadMore,
                icon: const Icon(Icons.expand_more_rounded, size: 18),
                label: Text('Load More (${totalCount - visibleCount} left)'),
              ),
            ),
          Text(
            'Showing $visibleCount of $totalCount products',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DataModePill extends StatelessWidget {
  const _DataModePill({
    required this.mode,
    required this.onTap,
  });

  final DataSourceMode mode;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDemo = mode == DataSourceMode.demo;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDemo
        ? (isDark
            ? AppColors.ophirGold.withValues(alpha: 0.2)
            : AppColors.warningSoft)
        : (isDark
            ? AppColors.ophirGreen.withValues(alpha: 0.22)
            : AppColors.mintTint);
    final fgColor = isDemo
        ? (isDark ? AppColors.ophirGold : AppColors.warningText)
        : (isDark ? const Color(0xFF9BE78F) : AppColors.ophirDeepGreen);
    final borderColor = fgColor.withValues(alpha: 0.35);

    return Tooltip(
      message: 'Tap to switch between Demo Data & Live Beeceptor API',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: borderColor.withValues(alpha: isDemo ? 0.55 : 1.0),
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: fgColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                isDemo ? 'DEMO' : 'LIVE API',
                style: TextStyle(
                  color: fgColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  const _ErrorStateView({
    required this.message,
    required this.isConfigIssue,
    required this.onRetry,
    required this.onConfigureApi,
    required this.onTryDemoMode,
  });

  final String message;
  final bool isConfigIssue;
  final VoidCallback onRetry;
  final VoidCallback onConfigureApi;
  final VoidCallback onTryDemoMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isConfigIssue
                      ? Icons.settings_ethernet_rounded
                      : Icons.cloud_off_rounded,
                  size: 56,
                  color: isConfigIssue
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  isConfigIssue
                      ? 'Configure Beeceptor CRUD API'
                      : 'Unable to reach server',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: isConfigIssue ? onConfigureApi : onRetry,
                      icon: Icon(
                        isConfigIssue
                            ? Icons.api_rounded
                            : Icons.refresh_rounded,
                      ),
                      label: Text(
                        isConfigIssue ? 'Configure API URL' : 'Retry',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: onTryDemoMode,
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Try Demo Data'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
