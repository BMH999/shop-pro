import 'package:material_ui/material_ui.dart';

import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';

/// Validated result returned from [ProductFormSheet].
class ProductFormResult {
  const ProductFormResult({
    required this.sku,
    required this.name,
    required this.category,
    required this.unitPrice,
    required this.costPrice,
    required this.stockQuantity,
    required this.lowStockThreshold,
    required this.supplier,
    required this.description,
  });

  final String sku;
  final String name;
  final ProductCategory category;
  final double unitPrice;
  final double costPrice;
  final int stockQuantity;
  final int lowStockThreshold;
  final String supplier;
  final String description;

  CreateProductParams toCreateParams() => CreateProductParams(
        sku: sku,
        name: name,
        category: category,
        unitPrice: unitPrice,
        costPrice: costPrice,
        stockQuantity: stockQuantity,
        lowStockThreshold: lowStockThreshold,
        supplier: supplier,
        description: description,
      );

  ProductEntity applyTo(ProductEntity existing) => existing.copyWith(
        sku: sku,
        name: name,
        category: category,
        unitPrice: unitPrice,
        costPrice: costPrice,
        stockQuantity: stockQuantity,
        lowStockThreshold: lowStockThreshold,
        supplier: supplier,
        description: description,
      );
}

/// Modal bottom sheet for creating or editing a ShopPro inventory product.
class ProductFormSheet extends StatefulWidget {
  const ProductFormSheet({super.key, this.initialProduct});

  final ProductEntity? initialProduct;

  static Future<ProductFormResult?> show(
    BuildContext context, {
    ProductEntity? initialProduct,
  }) {
    return showModalBottomSheet<ProductFormResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => ProductFormSheet(initialProduct: initialProduct),
    );
  }

  @override
  State<ProductFormSheet> createState() => _ProductFormSheetState();
}

class _ProductFormSheetState extends State<ProductFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _skuController;
  late final TextEditingController _nameController;
  late final TextEditingController _unitPriceController;
  late final TextEditingController _costPriceController;
  late final TextEditingController _stockController;
  late final TextEditingController _thresholdController;
  late final TextEditingController _supplierController;
  late final TextEditingController _descriptionController;

  late ProductCategory _category;

  bool get _isEditing => widget.initialProduct != null;

  @override
  void initState() {
    super.initState();
    final p = widget.initialProduct;
    _skuController = TextEditingController(text: p?.sku ?? '');
    _nameController = TextEditingController(text: p?.name ?? '');
    _unitPriceController = TextEditingController(
      text: p != null ? p.unitPrice.toStringAsFixed(2) : '',
    );
    _costPriceController = TextEditingController(
      text: p != null ? p.costPrice.toStringAsFixed(2) : '',
    );
    _stockController = TextEditingController(
      text: p != null ? '${p.stockQuantity}' : '0',
    );
    _thresholdController = TextEditingController(
      text: p != null ? '${p.lowStockThreshold}' : '10',
    );
    _supplierController = TextEditingController(text: p?.supplier ?? '');
    _descriptionController = TextEditingController(text: p?.description ?? '');
    _category = p?.category ?? ProductCategory.beverages;
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    _unitPriceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _thresholdController.dispose();
    _supplierController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  double? get _liveMarginPercent {
    final unit = double.tryParse(_unitPriceController.text.trim());
    final cost = double.tryParse(_costPriceController.text.trim());
    if (unit == null || cost == null || unit <= 0) return null;
    return ((unit - cost) / unit) * 100;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      ProductFormResult(
        sku: _skuController.text.trim().toUpperCase(),
        name: _nameController.text.trim(),
        category: _category,
        unitPrice: double.parse(_unitPriceController.text.trim()),
        costPrice: double.tryParse(_costPriceController.text.trim()) ?? 0.0,
        stockQuantity: int.parse(_stockController.text.trim()),
        lowStockThreshold: int.tryParse(_thresholdController.text.trim()) ?? 10,
        supplier: _supplierController.text.trim(),
        description: _descriptionController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final margin = _liveMarginPercent;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit Product' : 'Add New Product',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _skuController,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'SKU *',
                        hintText: 'BEV-1001',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'SKU required';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<ProductCategory>(
                      initialValue: _category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                      ),
                      items: ProductCategory.values
                          .map(
                            (c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.label),
                            ),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) setState(() => _category = value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Product Name *',
                  hintText: 'e.g., Arabica Espresso Beans (1kg)',
                ),
                validator: (v) {
                  if (v == null || v.trim().length < 2) {
                    return 'Enter a valid product name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _unitPriceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Selling Price *',
                        prefixText: r'$ ',
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Invalid price';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _costPriceController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Unit Cost',
                        prefixText: r'$ ',
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return null;
                        final parsed = double.tryParse(v.trim());
                        if (parsed == null || parsed < 0) {
                          return 'Invalid cost';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              if (margin != null) ...[
                const SizedBox(height: 6),
                Text(
                  'Estimated Gross Margin: ${margin.toStringAsFixed(1)}%',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: margin >= 0
                        ? const Color(0xFF15803D)
                        : theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Stock Quantity *',
                      ),
                      validator: (v) {
                        final parsed = int.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Invalid qty';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _thresholdController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Low-Stock Alert',
                      ),
                      validator: (v) {
                        final parsed = int.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed < 0) {
                          return 'Invalid alert';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _supplierController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Supplier / Vendor',
                  hintText: 'e.g., Highland Roasters Co.',
                  prefixIcon: Icon(Icons.local_shipping_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Notes / Description',
                  hintText: 'Packaging details, storage notes, barcode info...',
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(_isEditing ? Icons.save_rounded : Icons.add_rounded),
                label: Text(_isEditing ? 'Save Changes' : 'Add Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
