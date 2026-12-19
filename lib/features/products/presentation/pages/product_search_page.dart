import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';

enum _SearchPreset {
  all('All'),
  lowStock('Low Stock'),
  outOfStock('Out'),
  highMargin('Margin 40%+'),
  topValue('Top Value');

  const _SearchPreset(this.label);

  final String label;
}

/// Dedicated Search screen launched from the AppBar search icon.
///
/// Queries DummyJSON's live `/products/search?q=...` endpoint (with debounce)
/// and combines with smart preset filters.
class ProductSearchPage extends StatefulWidget {
  const ProductSearchPage({super.key, this.repository});

  final ProductRepository? repository;

  @override
  State<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  final _controller = TextEditingController();
  Timer? _debounce;

  String _query = '';
  _SearchPreset _preset = _SearchPreset.all;
  bool _isSearchingRemote = false;
  List<ProductEntity>? _remoteResults;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() => _query = value);
    _debounce?.cancel();

    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _remoteResults = null;
        _isSearchingRemote = false;
      });
      return;
    }

    final repo = widget.repository;
    if (repo == null) return;

    _debounce = Timer(const Duration(milliseconds: 320), () async {
      if (!mounted) return;
      setState(() => _isSearchingRemote = true);
      try {
        final fetched = await repo.searchProducts(trimmed);
        if (!mounted || _query.trim() != trimmed) return;
        setState(() {
          _remoteResults = fetched;
          _isSearchingRemote = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _isSearchingRemote = false);
      }
    });
  }

  List<ProductEntity> _applyPreset(List<ProductEntity> source) {
    final normalized = _query.trim().toLowerCase();

    final filtered = source.where((p) {
      if (_remoteResults == null && normalized.isNotEmpty) {
        final match = p.name.toLowerCase().contains(normalized) ||
            p.sku.toLowerCase().contains(normalized) ||
            p.supplier.toLowerCase().contains(normalized) ||
            p.category.label.toLowerCase().contains(normalized);
        if (!match) return false;
      }
      return switch (_preset) {
        _SearchPreset.all => true,
        _SearchPreset.lowStock => p.stockStatus == StockStatus.lowStock,
        _SearchPreset.outOfStock => p.stockStatus == StockStatus.outOfStock,
        _SearchPreset.highMargin => p.profitMarginPercent >= 40.0,
        _SearchPreset.topValue => true,
      };
    }).toList();

    if (_preset == _SearchPreset.topValue) {
      filtered.sort(
        (a, b) => b.inventoryRetailValue.compareTo(a.inventoryRetailValue),
      );
    } else if (_preset == _SearchPreset.highMargin) {
      filtered.sort(
        (a, b) => b.profitMarginPercent.compareTo(a.profitMarginPercent),
      );
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _onQueryChanged,
          decoration: InputDecoration(
            hintText: 'Search products, SKU, brand...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _controller.clear();
                      _onQueryChanged('');
                    },
                  )
                : null,
          ),
        ),
        bottom: _isSearchingRemote
            ? const PreferredSize(
                preferredSize: Size.fromHeight(2),
                child: LinearProgressIndicator(minHeight: 2),
              )
            : null,
      ),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          final baseList = _remoteResults ?? state.products;
          final results = _applyPreset(baseList);

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _SearchPreset.values.map((preset) {
                            final selected = _preset == preset;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: Text(preset.label),
                                selected: selected,
                                onSelected: (_) =>
                                    setState(() => _preset = preset),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                    Expanded(
                      child: results.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.search_off_rounded,
                                    size: 48,
                                    color:
                                        AppColors.red.withValues(alpha: 0.45),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'No matching products',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                              itemCount: results.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final product = results[index];
                                return ProductCard(
                                  product: product,
                                  onTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => BlocProvider.value(
                                          value: context.read<ProductBloc>(),
                                          child: ProductDetailPage(
                                            productId: product.id,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  onIncrementStock: () {
                                    context.read<ProductBloc>().add(
                                          ProductStockAdjusted(
                                            productId: product.id,
                                            delta: 1,
                                          ),
                                        );
                                  },
                                  onDecrementStock: () {
                                    context.read<ProductBloc>().add(
                                          ProductStockAdjusted(
                                            productId: product.id,
                                            delta: -1,
                                          ),
                                        );
                                  },
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
