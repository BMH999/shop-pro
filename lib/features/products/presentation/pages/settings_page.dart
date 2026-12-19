import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config/api_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../domain/entities/product_entity.dart';
import '../bloc/product_bloc.dart';
import '../bloc/product_event.dart';
import '../bloc/product_state.dart';

/// Pro Settings & API Control Center for Shop Pro.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key, required this.apiConfig});

  final ApiConfig apiConfig;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.apiConfig.endpointUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  Future<void> _exportCsv(List<ProductEntity> items) async {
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

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<ProductBloc, ProductState>(
        builder: (context, state) {
          final isDemo = state.dataSourceMode == DataSourceMode.demo;

          return SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    // Data Source & Beeceptor API Card
                    Text(
                      'Data Source & Beeceptor REST API',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SegmentedButton<DataSourceMode>(
                                segments: const [
                                  ButtonSegment(
                                    value: DataSourceMode.demo,
                                    icon: Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 16,
                                    ),
                                    label: Text('Demo Data'),
                                  ),
                                  ButtonSegment(
                                    value: DataSourceMode.liveApi,
                                    icon: Icon(
                                      Icons.cloud_done_rounded,
                                      size: 16,
                                    ),
                                    label: Text('Beeceptor API'),
                                  ),
                                ],
                                selected: {state.dataSourceMode},
                                onSelectionChanged: (selection) {
                                  context.read<ProductBloc>().add(
                                        DataSourceModeChanged(selection.first),
                                      );
                                },
                              ),
                              const SizedBox(height: 14),
                              if (isDemo) ...[
                                Text(
                                  'Running with 14 preloaded retail POS records in memory. Switch to Beeceptor API anytime to sync with a live REST endpoint.',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    context
                                        .read<ProductBloc>()
                                        .add(const DemoDataReset());
                                  },
                                  icon: const Icon(Icons.restart_alt_rounded),
                                  label: const Text('Reset Demo Dataset'),
                                ),
                              ] else ...[
                                TextFormField(
                                  controller: _urlController,
                                  keyboardType: TextInputType.url,
                                  decoration: const InputDecoration(
                                    labelText: 'Beeceptor Collection URL',
                                    hintText:
                                        'https://<id>.free.beeceptor.com/api/products',
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        !ApiConfig.isValidUrl(value)) {
                                      return 'Enter a valid http:// or https:// URL';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  onPressed: () {
                                    if (!_formKey.currentState!.validate()) {
                                      return;
                                    }
                                    context.read<ProductBloc>().add(
                                          ApiEndpointUpdated(
                                            ApiConfig.normalizeUrl(
                                              _urlController.text,
                                            ),
                                          ),
                                        );
                                  },
                                  icon: const Icon(Icons.link_rounded),
                                  label: const Text('Save & Connect'),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Appearance & Tools
                    Text(
                      'Preferences & Tools',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Column(
                        children: [
                          if (themeCubit != null)
                            SwitchListTile(
                              secondary: Icon(
                                isDark
                                    ? Icons.dark_mode_rounded
                                    : Icons.light_mode_rounded,
                                color: AppColors.red,
                              ),
                              title: const Text(
                                'Dark Mode',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              subtitle: const Text(
                                'Toggle clean White or Charcoal Dark theme',
                              ),
                              value: isDark,
                              onChanged: (_) => themeCubit.toggleTheme(
                                MediaQuery.platformBrightnessOf(context),
                              ),
                            ),
                          if (themeCubit != null) const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.download_rounded,
                              color: AppColors.red,
                            ),
                            title: const Text(
                              'Export Inventory CSV',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              'Copy ${state.products.length} products to clipboard',
                            ),
                            onTap: state.products.isEmpty
                                ? null
                                : () => _exportCsv(state.products),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading: const Icon(
                              Icons.auto_awesome_rounded,
                              color: AppColors.red,
                            ),
                            title: const Text(
                              'Seed 3 Sample Products',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: const Text(
                              'POST sample retail items to active data source',
                            ),
                            onTap: state.isSubmitting
                                ? null
                                : () => context
                                    .read<ProductBloc>()
                                    .add(const DemoProductsSeeded()),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // About Shop Pro
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                'assets/icon/app_icon.png',
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Icon(
                                  Icons.inventory_2_rounded,
                                  size: 40,
                                  color: AppColors.red,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Shop Pro',
                                    style:
                                        theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'v1.0.0 • Clean Architecture • BLoC • Beeceptor REST API',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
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
