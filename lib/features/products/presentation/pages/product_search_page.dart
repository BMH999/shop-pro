import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';
import '../widgets/product_card.dart';
import '../widgets/product_form_sheet.dart';
import 'product_detail_page.dart';

enum _SmartSearchPreset {
  all('All Items'),
  lowStock('Low Stock'),
  outOfStock('Out of Stock'),
  highMargin('High Margin 40%+'),
  topValue('Top Value');

  const _SmartSearchPreset(this.label);

  final String label;
}

/// Dedicated Pro Search & Discovery screen with instant filtering,
/// recent search history, smart presets, and category pills.
class ProductSearchPage extends StatefulWidget {
  const ProductSearchPage({super.key});

  @override
  State<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  final _controller = TextEditingController();
  final List<String> _recentQueries = [
    'Espresso',
    'Thermal',
    'Scanner',
    'Ophir',
  ];

  String _query = '';
  _SmartSearchPreset _preset = _SmartSearchPreset.all;
  ProductCategory? _category;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _applyQuery(String value, {bool saveToRecent = false}) {
    setState(() {
      _query = value;
      if (_controller.text != value) {
        _controller.text = value;
        _controller.selection = TextSelection.collapsed(offset: value.length);
      }
      final trimmed = value.trim();
      if (saveToRecent && trimmed.length >= 2) {
        _recentQueries.removeWhere(
          (q) => q.toLowerCase() == trimmed.toLowerCase(),
        );
        _recentQueries.insert(0, trimmed);
        if (_recentQueries.length > 6) {
          _recentQueries.removeLast();
        }
      }
    });
  }

  List<ProductEntity> _computeResults(List<ProductEntity> allProducts) {
    final normalized = _query.trim().toLowerCase();

    var results = allProducts.where((p) {
      if (_category != null && p.category != _category) return false;
      if (normalized.isNotEmpty) {
        final match = p.name.toLowerCase().contains(normalized) ||
            p.sku.toLowerCase().contains(normalized) ||
            p.supplier.toLowerCase().contains(normalized) ||
            p.description.toLowerCase().contains(normalized);
        if (!match) return false;
      }
      return switch (_preset) {
        _SmartSearchPreset.all => true,
        _SmartSearchPreset.lowStock => p.stockStatus == StockStatus.lowStock,
        _SmartSearchPreset.outOfStock =>
          p.stockStatus == StockStatus.outOfStock,
        _SmartSearchPreset.highMargin => p.profitMarginPercent >= 40.0,
        _SmartSearchPreset.topValue => true,
      };
    }).toList();

    if (_preset == _SmartSearchPreset.topValue) {
      results.sort(
        (a, b) => b.inventoryRetailValue.compareTo(a.inventoryRetailValue),
      );
    } else if (_preset == _SmartSearchPreset.highMargin) {
      results.sort(
        (a, b) => b.profitMarginPercent.compareTo(a.profitMarginPercent),
      );
    }

    return results;
  }

  Future<void> _openEditSheet(ProductEntity product) async {
    final result =
        await ProductFormSheet.show(context, initialProduct: product);
    if (result != null && mounted) {
      context.read<ProductBloc>().add(ProductUpdated(result.applyTo(product)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Search'),
        actions: [
          if (_query.isNotEmpty ||
              _preset != _SmartSearchPreset.all ||
              _category != null)
            TextButton(
              onPressed: () {
                _applyQuery('');
                setState(() {
                  _preset = _SmartSearchPreset.all;
                  _category = null;
                });
              },
              child: const Text('Reset'),
            ),
        ],
      ),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          final results = _computeResults(state.products);

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 880),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextField(
                            controller: _controller,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (v) =>
                                _applyQuery(v, saveToRecent: true),
                            onChanged: _applyQuery,
                            decoration: InputDecoration(
                              hintText:
                                  'Search name, SKU, supplier, or notes...',
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.red,
                              ),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () => _applyQuery(''),
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Smart Preset Chips
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _SmartSearchPreset.values.map((preset) {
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
                          const SizedBox(height: 8),

                          // Category Filter Chips
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: ProductCategory.values.map((cat) {
                                final selected = _category == cat;
                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: FilterChip(
                                    label: Text(cat.label),
                                    selected: selected,
                                    onSelected: (_) => setState(
                                      () => _category = selected ? null : cat,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),

                          if (_query.isEmpty && _recentQueries.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              'Quick Searches',
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: _recentQueries.map((term) {
                                return InputChip(
                                  avatar: const Icon(
                                    Icons.history_rounded,
                                    size: 16,
                                  ),
                                  label: Text(term),
                                  onPressed: () => _applyQuery(term),
                                  onDeleted: () {
                                    setState(() => _recentQueries.remove(term));
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: Text(
                        '${results.length} ${results.length == 1 ? 'result' : 'results'} found',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Expanded(
                      child: results.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.search_off_rounded,
                                      size: 56,
                                      color: AppColors.red
                                          .withValues(alpha: 0.45),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      'No matching products',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Try a different SKU, supplier, or preset filter.',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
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
                                  onEdit: () => _openEditSheet(product),
                                  onDelete: () {
                                    context
                                        .read<ProductBloc>()
                                        .add(ProductDeleted(product.id));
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
