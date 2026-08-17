import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../data/services/import_export_service.dart';
import '../../widgets/common/common_widgets.dart';

/// 导入导出对话框
class ImportExportDialog extends StatefulWidget {
  const ImportExportDialog({super.key});

  @override
  State<ImportExportDialog> createState() => _ImportExportDialogState();
}

class _ImportExportDialogState extends State<ImportExportDialog> {
  bool _busy = false;

  Future<void> _export() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final path = await ImportExportService.instance.exportPersonalTree();
      if (!mounted) return;
      showSnack(context, '${l10n.setExportSuccess}: $path');
    } catch (e) {
      if (mounted) showSnack(context, l10n.setExportFail);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _import() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final count = await ImportExportService.instance.importPersonalTree();
      if (!mounted) return;
      if (count < 0) {
        showSnack(context, l10n.setImportFail);
      } else if (count == 0) {
        showSnack(context, l10n.empty);
      } else {
        showSnack(context, '${l10n.setImportSuccess} ($count)');
      }
    } catch (e) {
      if (mounted) showSnack(context, l10n.setImportFail);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.settings),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _button(
            icon: Icons.file_download_outlined,
            label: l10n.skillExport,
            onPressed: _busy ? null : _export,
          ),
          const SizedBox(height: 8),
          _button(
            icon: Icons.file_upload_outlined,
            label: l10n.skillImport,
            onPressed: _busy ? null : _import,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
      ],
    );
  }

  Widget _button({
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
      ),
    );
  }
}
