import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/error/api_exception.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/api_settings_dialog.dart';
import '../widgets/inventory_summary_header.dart';
import '../widgets/product_card.dart';
import '../widgets/product_form_sheet.dart';
import 'product_detail_page.dart';

/// Main ShopPro Inventory dashboard backed by Beeceptor's Free CRUD REST API.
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
          'Delete "${product.name}" (${product.sku})? This action cannot be undone.',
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<ProductBloc, ProductState>(
      listenWhen: (previous, current) =>
          previous.feedback != current.feedback && current.feedback != null,
      listener: (context, state) {
        final feedback = state.feedback;
        if (feedback == null) return;

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(feedback.message),
              behavior: SnackBarBehavior.floating,
              backgroundColor:
                  feedback.isError ? theme.colorScheme.error : null,
            ),
          );

        context.read<ProductBloc>().add(const ProductFeedbackCleared());
      },
      builder: (context, state) {
        final filtered = state.filteredProducts;

        return Scaffold(
          appBar: AppBar(
            title: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ShopPro Inventory'),
                Text(
                  'SME POS & Stock Manager',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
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
              PopupMenuButton<ProductSortOption>(
                tooltip: 'Sort inventory',
                icon: const Icon(Icons.sort_rounded),
                initialValue: state.sortOption,
                onSelected: (option) {
                  context.read<ProductBloc>().add(ProductsSortChanged(option));
                },
                itemBuilder: (context) => ProductSortOption.values
                    .map(
                      (option) => PopupMenuItem(
                        value: option,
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
                    )
                    .toList(),
              ),
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh_rounded),
                onPressed: () =>
                    context.read<ProductBloc>().add(const ProductsRefreshed()),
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
                      child: _buildBody(context, state, filtered),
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
    List<ProductEntity> filtered,
  ) {
    if (state.status == ProductListStatus.initial ||
        state.status == ProductListStatus.loading) {
      return const Center(child: CircularProgressIndicator());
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

    if (filtered.isEmpty) {
      return RefreshIndicator(
        onRefresh: () async {
          context.read<ProductBloc>().add(const ProductsRefreshed());
        },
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
                  : 'Add a product manually or load sample retail POS items to test Beeceptor CRUD right away.',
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
      onRefresh: () async {
        final bloc = context.read<ProductBloc>();
        bloc.add(const ProductsRefreshed());
        await bloc.stream.first;
      },
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        itemCount: filtered.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final product = filtered[index];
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
    final dotColor =
        isDemo ? const Color(0xFFD97706) : const Color(0xFF16A34A);
    final bgColor = isDemo
        ? const Color(0xFFFEF3C7)
        : const Color(0xFFDCFCE7);
    final textColor = isDemo
        ? const Color(0xFF92400E)
        : const Color(0xFF166534);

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
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                isDemo ? 'DEMO' : 'LIVE API',
                style: TextStyle(
                  color: textColor,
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
