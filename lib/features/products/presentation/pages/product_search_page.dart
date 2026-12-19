import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/product_entity.dart';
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

/// Minimalist, instant Smart Search screen for Shop Pro.
class ProductSearchPage extends StatefulWidget {
  const ProductSearchPage({super.key});

  @override
  State<ProductSearchPage> createState() => _ProductSearchPageState();
}

class _ProductSearchPageState extends State<ProductSearchPage> {
  final _controller = TextEditingController();
  String _query = '';
  _SearchPreset _preset = _SearchPreset.all;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<ProductEntity> _computeResults(List<ProductEntity> allProducts) {
    final normalized = _query.trim().toLowerCase();

    final results = allProducts.where((p) {
      if (normalized.isNotEmpty) {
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
      results.sort(
        (a, b) => b.inventoryRetailValue.compareTo(a.inventoryRetailValue),
      );
    } else if (_preset == _SearchPreset.highMargin) {
      results.sort(
        (a, b) => b.profitMarginPercent.compareTo(a.profitMarginPercent),
      );
    }

    return results;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Search')),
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
                        children: [
                          TextField(
                            controller: _controller,
                            onChanged: (v) => setState(() => _query = v),
                            decoration: InputDecoration(
                              hintText: 'Search product, SKU, supplier...',
                              prefixIcon: const Icon(
                                Icons.search_rounded,
                                color: AppColors.red,
                              ),
                              suffixIcon: _query.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.close_rounded),
                                      onPressed: () {
                                        _controller.clear();
                                        setState(() => _query = '');
                                      },
                                    )
                                  : null,
                            ),
                          ),
                          const SizedBox(height: 10),
                          SingleChildScrollView(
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
                        ],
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
                                    'No matches found',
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
