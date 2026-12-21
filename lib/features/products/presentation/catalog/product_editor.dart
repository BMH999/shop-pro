part of 'catalog_page.dart';

class _ProductEditor extends StatefulWidget {
  const _ProductEditor(this.product);
  final ProductEntity? product;
  @override
  State<_ProductEditor> createState() => _ProductEditorState();
}

class _ProductEditorState extends State<_ProductEditor> {
  final form = GlobalKey<FormState>();
  ProductEntity? get original => widget.product;
  late final name = TextEditingController(text: original?.fields.name);
  late final sku = TextEditingController(text: original?.fields.sku);
  late final price = TextEditingController(
    text: original?.fields.unitPrice.toStringAsFixed(2),
  );
  late final stock = TextEditingController(
    text: original?.fields.stockQuantity.toString(),
  );
  late final description = TextEditingController(
    text: original?.fields.description,
  );
  late final category = TextEditingController(text: original?.fields.category);
  bool attempted = false;
  @override
  void dispose() {
    for (final field in [name, sku, price, stock, category, description]) {
      field.dispose();
    }
    super.dispose();
  }

  void submit() {
    final bloc = context.read<ProductBloc>();
    if (bloc.state.isSubmitting || !form.currentState!.validate()) return;
    attempted = true;
    final p = original;
    final input = ProductInput(
      name: name.text.trim(),
      sku: sku.text.trim().toUpperCase(),
      unitPrice: double.parse(price.text.trim()),
      stockQuantity: int.parse(stock.text.trim()),
      category: category.text.trim().isEmpty ? 'other' : category.text.trim(),
      description: description.text.trim(),
    );
    bloc.add(
      p == null ? ProductCreated(input) : ProductUpdated(p.withFields(input)),
    );
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ProductBloc, ProductState>(
    listenWhen: (prev, next) =>
        attempted && prev.isSubmitting && !next.isSubmitting,
    listener: (context, state) {
      if (state.feedback?.isError == false) Navigator.pop(context, true);
    },
    builder: (context, state) {
      final busy = state.isSubmitting;
      return PopScope(
        canPop: !busy,
        child: AlertDialog(
          scrollable: true,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 18,
          ),
          title: Text(original == null ? 'New product' : 'Edit product'),
          content: SizedBox(
            width: 430,
            child: Form(
              key: form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (original?.isLocalDraft == true)
                    const Text('This product exists only in this session.'),
                  TextFormField(
                    controller: name,
                    enabled: !busy,
                    decoration: const InputDecoration(labelText: 'Name'),
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Enter a name' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: sku,
                    enabled: !busy,
                    decoration: const InputDecoration(labelText: 'SKU'),
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final key = (v ?? '').trim().toUpperCase();
                      if (key.isEmpty) return 'Enter a SKU';
                      if (state.products.any(
                        (p) =>
                            p.id != original?.id &&
                            p.fields.sku.toUpperCase() == key,
                      )) {
                        return 'SKU already in use';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: price,
                    enabled: !busy,
                    decoration: const InputDecoration(labelText: 'Price (USD)'),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        RegExp(r'^\d{1,9}(\.\d{1,2})?$')
                            .hasMatch((v ?? '').trim())
                        ? null
                        : 'Use a price like 12.50',
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: stock,
                    enabled: !busy,
                    decoration: const InputDecoration(labelText: 'Stock'),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        RegExp(r'^\d{1,9}$').hasMatch((v ?? '').trim())
                        ? null
                        : 'Enter a whole number of 0 or more',
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: category,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'Category (optional)',
                    ),
                    textInputAction: TextInputAction.next,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: description,
                    enabled: !busy,
                    decoration: const InputDecoration(
                      labelText: 'Description (optional)',
                    ),
                    maxLines: 2,
                  ),
                  if (busy) const LinearProgressIndicator(),
                  if (attempted && state.feedback?.isError == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        state.feedback!.message,
                        style: const TextStyle(color: AppColors.red),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: busy ? null : () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: busy ? null : submit,
              child: Text(busy ? 'Saving…' : 'Save'),
            ),
          ],
        ),
      );
    },
  );
}
