import 'package:material_ui/material_ui.dart';

import '../../../../core/config/api_config.dart';

/// Dialog for switching between Interactive Demo Data and Live Beeceptor CRUD API.
class ApiSettingsDialog extends StatefulWidget {
  const ApiSettingsDialog({
    super.key,
    required this.currentUrl,
    required this.currentMode,
    required this.onSaveLiveUrl,
    required this.onSwitchMode,
    required this.onResetDemoData,
  });

  final String currentUrl;
  final DataSourceMode currentMode;
  final ValueChanged<String> onSaveLiveUrl;
  final ValueChanged<DataSourceMode> onSwitchMode;
  final VoidCallback onResetDemoData;

  static Future<void> show(
    BuildContext context, {
    required String currentUrl,
    required DataSourceMode currentMode,
    required ValueChanged<String> onSaveLiveUrl,
    required ValueChanged<DataSourceMode> onSwitchMode,
    required VoidCallback onResetDemoData,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ApiSettingsDialog(
        currentUrl: currentUrl,
        currentMode: currentMode,
        onSaveLiveUrl: onSaveLiveUrl,
        onSwitchMode: onSwitchMode,
        onResetDemoData: onResetDemoData,
      ),
    );
  }

  @override
  State<ApiSettingsDialog> createState() => _ApiSettingsDialogState();
}

class _ApiSettingsDialogState extends State<ApiSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;
  late DataSourceMode _selectedMode;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.currentUrl);
    _selectedMode = widget.currentMode;
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _handleApply() {
    if (_selectedMode == DataSourceMode.demo) {
      widget.onSwitchMode(DataSourceMode.demo);
      Navigator.of(context).pop();
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    widget.onSaveLiveUrl(ApiConfig.normalizeUrl(_urlController.text));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDemo = _selectedMode == DataSourceMode.demo;

    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.hub_rounded),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Data Source & API',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<DataSourceMode>(
                segments: const [
                  ButtonSegment(
                    value: DataSourceMode.demo,
                    icon: Icon(Icons.auto_awesome_rounded, size: 16),
                    label: Text('Demo Data'),
                  ),
                  ButtonSegment(
                    value: DataSourceMode.liveApi,
                    icon: Icon(Icons.cloud_done_rounded, size: 16),
                    label: Text('Beeceptor API'),
                  ),
                ],
                selected: {_selectedMode},
                onSelectionChanged: (selection) {
                  setState(() => _selectedMode = selection.first);
                },
              ),
              const SizedBox(height: 16),
              if (isDemo) ...[
                Text(
                  'Interactive Demo Mode uses preloaded SME retail & POS dummy records in memory so you can test full CRUD, stock controls, margin calculations, search, and filters offline.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () {
                    widget.onResetDemoData();
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('Reset Demo Dataset'),
                ),
              ] else ...[
                Text(
                  'Create a free stateful CRUD API at beeceptor.com/crud-api/ (e.g. /api/products) and paste your collection URL below:',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _urlController,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Beeceptor Collection URL',
                    hintText: 'https://<id>.free.beeceptor.com/api/products',
                  ),
                  validator: (value) {
                    if (value == null || !ApiConfig.isValidUrl(value)) {
                      return 'Enter a valid http:// or https:// URL';
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _handleApply,
          child: Text(isDemo ? 'Use Demo Data' : 'Connect Live API'),
        ),
      ],
    );
  }
}
