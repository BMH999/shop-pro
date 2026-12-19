import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/error/api_exception.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/api_settings_dialog.dart';
import '../widgets/inventory_skeleton_loader.dart';
import '../widgets/inventory_summary_header.dart';
import '../widgets/product_card.dart';
import '../widgets/product_form_sheet.dart';
import 'product_detail_page.dart';
import 'product_search_page.dart';

/// Clean, minimalist primary Inventory screen for Shop Pro.
///
/// Search lives in the dedicated Search tab; API/Theme/CSV live in Settings.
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

  Future<bool> _confirmDelete(ProductEntity product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Remove "${product.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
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

        final undoProduct = feedback.undoProduct;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(feedback.message),
              behavior: SnackBarBehavior.floating,
              backgroundColor: feedback.isError ? AppColors.red : null,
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
                    width: 28,
                    height: 28,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(
                      Icons.inventory_2_rounded,
                      size: 24,
                      color: AppColors.red,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Flexible(
                  child: Text('Shop Pro', overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: 'Search products',
                icon: const Icon(Icons.search_rounded),
                onPressed: () {
                  final bloc = context.read<ProductBloc>();
                  final repo = sl.isRegistered<ProductRepository>()
                      ? sl<ProductRepository>()
                      : null;
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider.value(
                        value: bloc,
                        child: ProductSearchPage(repository: repo),
                      ),
                    ),
                  );
                },
              ),
              PopupMenuButton<ProductSortOption>(
                tooltip: 'Sort',
                icon: const Icon(Icons.swap_vert_rounded),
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
                              color: state.sortOption == option
                                  ? AppColors.red
                                  : null,
                            ),
                            const SizedBox(width: 8),
                            Text(option.label),
                          ],
                        ),
                      ),
                    )
                    .toList(),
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
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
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
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: ProductCategory.values.map((category) {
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
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _buildBody(
                        context,
                        theme,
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
    ThemeData theme,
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
            const SizedBox(height: 40),
            Icon(
              Icons.inventory_2_outlined,
              size: 56,
              color: AppColors.red.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 14),
            Text(
              state.hasActiveFilters ? 'No matching items' : 'No products yet',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (!state.hasActiveFilters) ...[
              const SizedBox(height: 16),
              Center(
                child: OutlinedButton.icon(
                  onPressed: state.isSubmitting
                      ? null
                      : () => context
                          .read<ProductBloc>()
                          .add(const DemoProductsSeeded()),
                  icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                  label: const Text('Load Sample Products'),
                ),
              ),
            ],
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 620;

          if (isWide) {
            return CustomScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent: 176,
                    ),
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => _buildProductTile(
                        context,
                        visibleItems[index],
                      ),
                      childCount: visibleItems.length,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  sliver: SliverToBoxAdapter(
                    child: _PaginationFooter(
                      visibleCount: visibleItems.length,
                      totalCount: allFiltered.length,
                      hasMore: state.hasMore,
                      isLoadingMore: state.isLoadingMore,
                      onLoadMore: () => context
                          .read<ProductBloc>()
                          .add(const ProductsLoadMoreRequested()),
                    ),
                  ),
                ),
              ],
            );
          }

          return ListView.separated(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 2, 16, 96),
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
              return _buildProductTile(context, visibleItems[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildProductTile(BuildContext context, ProductEntity product) {
    return Dismissible(
      key: ValueKey('product_${product.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: AppColors.white,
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
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              ),
            )
          else if (hasMore)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: onLoadMore,
                child: Text('Load More (${totalCount - visibleCount})'),
              ),
            ),
          Text(
            '$visibleCount of $totalCount',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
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
                      ? Icons.link_off_rounded
                      : Icons.cloud_off_rounded,
                  size: 48,
                  color: AppColors.red,
                ),
                const SizedBox(height: 14),
                Text(
                  isConfigIssue
                      ? 'Configure Beeceptor CRUD API'
                      : 'Connection error',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton(
                      onPressed: isConfigIssue ? onConfigureApi : onRetry,
                      child: Text(
                        isConfigIssue ? 'Configure API URL' : 'Retry',
                      ),
                    ),
                    OutlinedButton(
                      onPressed: onTryDemoMode,
                      child: const Text('Use Demo Data'),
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
