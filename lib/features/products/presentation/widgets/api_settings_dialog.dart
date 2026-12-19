import 'package:material_ui/material_ui.dart';

import '../../../../core/config/api_config.dart';

/// Dialog allowing runtime inspection and update of the Beeceptor CRUD API URL.
class ApiSettingsDialog extends StatefulWidget {
  const ApiSettingsDialog({
    super.key,
    required this.currentUrl,
    required this.onSave,
  });

  final String currentUrl;
  final ValueChanged<String> onSave;

  static Future<void> show(
    BuildContext context, {
    required String currentUrl,
    required ValueChanged<String> onSave,
  }) {
    return showDialog<void>(
      context: context,
      builder: (_) => ApiSettingsDialog(
        currentUrl: currentUrl,
        onSave: onSave,
      ),
    );
  }

  @override
  State<ApiSettingsDialog> createState() => _ApiSettingsDialogState();
}

class _ApiSettingsDialogState extends State<ApiSettingsDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: widget.currentUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _handleSave() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSave(ApiConfig.normalizeUrl(_urlController.text));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Row(
        children: [
          Icon(Icons.api_rounded),
          SizedBox(width: 10),
          Text('Beeceptor API Endpoint'),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create a free stateful CRUD API at beeceptor.com/crud-api/ (e.g. /api/products) and paste your collection URL below:',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _urlController,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Collection URL',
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
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _urlController.text = ApiConfig.defaultEndpointUrl;
          },
          child: const Text('Reset Default'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _handleSave,
          child: const Text('Save & Connect'),
        ),
      ],
    );
  }
}
