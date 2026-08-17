import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../data/objectbox/objectbox_service.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/import_export_service.dart';
import '../../widgets/common/common_widgets.dart';
import 'about_page.dart';
import 'api_key_dialog.dart';

/// 设置页：语言/主题/AI 配置/通知/数据管理
class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  final _settings = SettingsRepository.instance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = ref.watch(languageProvider);
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('⚙️ ${l10n.settings}'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          // 语言
          _sectionTitle(l10n.setLanguage),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text(l10n.setLanguage),
            trailing: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'zh', label: Text('中文')),
                ButtonSegment(value: 'en', label: Text('EN')),
              ],
              selected: {language},
              onSelectionChanged: (set) {
                _settings.language = set.first;
                ref.read(languageProvider.notifier).state = set.first;
              },
            ),
          ),
          // 主题
          _sectionTitle(l10n.setTheme),
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(l10n.setTheme),
            trailing: DropdownButton<String>(
              value: themeMode,
              items: [
                DropdownMenuItem(
                  value: 'system',
                  child: Text(l10n.setThemeSystem),
                ),
                DropdownMenuItem(
                  value: 'light',
                  child: Text(l10n.setThemeLight),
                ),
                DropdownMenuItem(
                  value: 'dark',
                  child: Text(l10n.setThemeDark),
                ),
              ],
              onChanged: (v) {
                if (v == null) return;
                _settings.themeMode = v;
                ref.read(themeModeProvider.notifier).state = v;
              },
            ),
          ),
          const Divider(),
          // AI 配置
          _sectionTitle(l10n.setAiConfig),
          ListTile(
            leading: const Icon(Icons.key_outlined),
            title: Text(l10n.setAiConfig),
            subtitle: Text(
              _settings.hasApiKey
                  ? '${l10n.setModel}: ${_settings.aiModel}'
                  : l10n.profileAiNeedKey,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await showDialog(
                context: context,
                builder: (_) => const ApiKeyDialog(),
              );
              setState(() {});
            },
          ),
          // 通知
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: Text(l10n.setNotification),
            value: _settings.notificationEnabled,
            onChanged: (v) {
              setState(() => _settings.notificationEnabled = v);
            },
          ),
          // 保持亮屏
          SwitchListTile(
            secondary: const Icon(Icons.screen_lock_portrait),
            title: Text(l10n.setKeepScreenOn),
            value: _settings.keepScreenOn,
            onChanged: (v) {
              setState(() => _settings.keepScreenOn = v);
            },
          ),
          const Divider(),
          // 数据管理
          _sectionTitle(l10n.settings),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: Text(l10n.setExportAll),
            onTap: () async {
              try {
                final path = await ImportExportService.instance.exportAll();
                if (path.isEmpty) return; // 用户取消
                if (mounted) showSnack(context, '${l10n.setExportSuccess}: $path');
              } catch (_) {
                if (mounted) showSnack(context, l10n.setExportFail);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.file_upload_outlined),
            title: Text(l10n.setImportData),
            onTap: () async {
              final ok = await showConfirmDialog(
                context,
                title: l10n.setImportData,
                message: l10n.setConfirmImport,
              );
              if (!ok) return;
              try {
                final count = await ImportExportService.instance.importPersonalTree();
                if (mounted) {
                  if (count > 0) {
                    showSnack(context, '${l10n.setImportSuccess} ($count)');
                    ref.read(skillVersionProvider.notifier).state++;
                  } else if (count == 0) {
                    showSnack(context, l10n.empty);
                  } else {
                    showSnack(context, l10n.setImportFail);
                  }
                }
              } catch (_) {
                if (mounted) showSnack(context, l10n.setImportFail);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.storage_outlined),
            title: Text(l10n.setDbSize),
            subtitle: Text(_dbSizeText()),
          ),
          const Divider(),
          // 关于
          _sectionTitle(l10n.setAbout),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.setAbout),
            subtitle: Text('MySkillTree · v${AppInfo.version}'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutPage()),
            ),
          ),
          // 版本与更新
          ListTile(
            leading: const Icon(Icons.new_releases_outlined),
            title: Text(l10n.setVersion),
            subtitle: Text('v${AppInfo.version} (build ${AppInfo.buildNumber})'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showChangelog(context),
          ),
          // 预览模式提示
          if (!ObjectBoxService.instance.isAvailable)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.setPreviewMode,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
      ),
    );
  }

  String _dbSizeText() {
    final dir = ObjectBoxService.instance.dbDirectory;
    if (dir == null) return '-';
    try {
      final d = Directory(dir);
      if (!d.existsSync()) return '-';
      var total = 0;
      for (final f in d.listSync(recursive: true)) {
        if (f is File) total += f.lengthSync();
      }
      return '${(total / 1024 / 1024).toStringAsFixed(1)} MB';
    } catch (_) {
      return '-';
    }
  }

  /// 版本更新日志
  void _showChangelog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('📋 版本更新 · v${AppInfo.version}'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final log in AppInfo.changelog)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(log, style: const TextStyle(fontSize: 13, height: 1.5)),
                ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
