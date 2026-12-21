import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/network/request_log.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';

part 'product_editor.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, required this.log});
  final RequestLog log;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final search = TextEditingController();
  final scroll = ScrollController();
  ProductBloc get bloc => context.read<ProductBloc>();
  @override
  void dispose() {
    search.dispose();
    scroll.dispose();
    super.dispose();
  }

  void reset() {
    search.clear();
    bloc.add(const ProductsSearchChanged(''));
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> edit([ProductEntity? product]) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          BlocProvider.value(value: bloc, child: _ProductEditor(product)),
    );
    if (!mounted || saved != true) return;
    final feedback = bloc.state.feedback;
    reset();
    bloc.add(const ProductsSortChanged(ProductSortOption.recent));
    if (feedback != null) notify(feedback.message);
  }

  void notify(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> remove(ProductEntity product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text(
          'Remove "${product.fields.name}" from ${product.isLocalDraft ? 'this session' : 'the catalog'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) bloc.add(ProductDeleted(product.id));
  }

  void showRequests() {
    final entries = widget.log.entries;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .85,
        maxWidth: 640,
      ),
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
          children: [
            Text('API requests', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'DummyJSON simulates writes. Refresh keeps successful changes for this session. Editing or deleting a newly created item is local only.',
            ),
            const Divider(height: 28),
            if (entries.isEmpty) const Text('No completed requests yet.'),
            for (final e in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${e.method} ${e.path}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${e.milliseconds} ms'),
                trailing: Text(
                  e.status?.toString() ?? 'Offline',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: e.status != null && e.status! < 400
                        ? const Color(0xff157344)
                        : AppColors.red,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ProductBloc, ProductState>(
    listenWhen: (before, after) =>
        before.feedback != after.feedback && after.feedback != null,
    listener: (context, state) {
      if (state.status != ProductListStatus.failure &&
          ModalRoute.of(context)?.isCurrent == true) {
        notify(state.feedback!.message);
      }
    },
    builder: (context, state) {
      final busy = state.busy;
      final rows = state.filteredProducts;
      final canWrite = !busy && state.status == ProductListStatus.loaded;
      final wide = MediaQuery.sizeOf(context).width >= 700;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Products'),
          actions: [
            IconButton(
              tooltip: 'API requests',
              onPressed: showRequests,
              icon: const Icon(Icons.swap_vert_rounded),
            ),
            IconButton(
              tooltip: 'Refresh',
              onPressed: busy ? null : () => bloc.add(const ProductsFetched()),
              icon: const Icon(Icons.refresh_rounded),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                children: [
                  if (busy) const LinearProgressIndicator(),
                  if (state.status == ProductListStatus.failure)
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.cloud_off_rounded, size: 38),
                              const SizedBox(height: 16),
                              Text(
                                state.feedback?.message ??
                                    'Unable to load products',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 14),
                              FilledButton(
                                onPressed: () =>
                                    bloc.add(const ProductsFetched()),
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else if (state.products.isNotEmpty ||
                      state.status == ProductListStatus.loaded) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: search,
                              onChanged: (value) {
                                if (scroll.hasClients) scroll.jumpTo(0);
                                bloc.add(ProductsSearchChanged(value));
                              },
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search),
                                hintText: 'Search products',
                                suffixIcon: state.searchQuery.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Clear search',
                                        onPressed: reset,
                                        icon: const Icon(Icons.close),
                                      ),
                              ),
                            ),
                          ),
                          PopupMenuButton<ProductSortOption>(
                            tooltip: 'Sort',
                            icon: const Icon(Icons.sort_rounded),
                            initialValue: state.sortOption,
                            onSelected: (s) => bloc.add(ProductsSortChanged(s)),
                            itemBuilder: (_) => [
                              for (final s in ProductSortOption.values)
                                PopupMenuItem(value: s, child: Text(s.label)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: scroll,
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount: rows.length + 1,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'DummyJSON • Simulated writes',
                                    style: const TextStyle(
                                      color: AppColors.inkMuted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    rows.isEmpty
                                        ? 'No products found'
                                        : '${rows.length} ${rows.length == 1 ? 'product' : 'products'}',
                                    style: const TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -.6,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                          final p = rows[index - 1];
                          return _ProductRow(
                            key: ValueKey(p.id),
                            product: p,
                            wide: wide,
                            edit: canWrite ? () => edit(p) : null,
                            remove: canWrite ? () => remove(p) : null,
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        floatingActionButton:
            canWrite && MediaQuery.viewInsetsOf(context).bottom == 0
            ? FloatingActionButton.extended(
                onPressed: () => edit(),
                icon: const Icon(Icons.add),
                label: const Text('New product'),
              )
            : null,
      );
    },
  );
}

class _ProductRow extends StatelessWidget {
  const _ProductRow({
    super.key,
    required this.product,
    required this.wide,
    required this.edit,
    required this.remove,
  });
  final ProductEntity product;
  final bool wide;
  final VoidCallback? edit, remove;
  @override
  Widget build(BuildContext context) {
    final p = product;
    const fallback = Icon(
      Icons.inventory_2_outlined,
      color: AppColors.inkMuted,
    );
    final price = '\$${p.fields.unitPrice.toStringAsFixed(2)}';
    final stock = '${p.fields.stockQuantity} in stock';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                height: wide ? 70 : 52,
                width: wide ? 70 : 52,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.offWhite,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: p.thumbnailUrl?.isNotEmpty == true
                    ? Image.network(
                        p.thumbnailUrl!,
                        excludeFromSemantics: true,
                        errorBuilder: (_, _, _) => fallback,
                      )
                    : fallback,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.fields.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.isLocalDraft
                          ? 'Local only • ${p.fields.sku}'
                          : '#${p.id} • ${p.fields.sku}',
                      style: const TextStyle(
                        color: AppColors.inkMuted,
                        fontSize: 12,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (!wide)
                      Text(
                        '$price  ·  $stock',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
              if (wide) ...[
                SizedBox(
                  width: 110,
                  child: Text(
                    price,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                SizedBox(width: 110, child: Text(stock)),
                IconButton(
                  tooltip: 'Edit ${p.fields.name}',
                  onPressed: edit,
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  tooltip: 'Delete ${p.fields.name}',
                  onPressed: remove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ] else
                PopupMenuButton<String>(
                  tooltip: 'Actions for ${p.fields.name}',
                  enabled: edit != null,
                  onSelected: (v) =>
                      v == 'edit' ? edit?.call() : remove?.call(),
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
