import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../widgets/link_text.dart';

/// 关于页面：从 assets/about.md 渲染（用户可自行编辑内容/放图片）
class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String? _md;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final md = await rootBundle.loadString('assets/about.md');
      if (mounted) setState(() => _md = md);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('ℹ️ ${l10n.setAbout}'),
        centerTitle: true,
      ),
      body: _md == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Text('无法加载 about.md\n$_error'),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _buildContent(context, _md!),
            ),
    );
  }

  /// 简易 Markdown 渲染（支持 # 标题 / **加粗** / 链接 / ![图片] / ---）
  Widget _buildContent(BuildContext context, String md) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lines = md.split('\n');
    final widgets = <Widget>[];

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i].trimRight();
      if (line.trim().isEmpty) continue;

      // 分隔线
      if (line.trim() == '---') {
        widgets.add(const Divider(height: 24));
        continue;
      }

      // 标题
      if (line.startsWith('### ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 4),
          child: Text(
            line.substring(4),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
        ));
        continue;
      }
      if (line.startsWith('## ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 6),
          child: Text(
            line.substring(3),
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ));
        continue;
      }
      if (line.startsWith('# ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            line.substring(2),
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ));
        continue;
      }

      // 图片 ![alt](path)
      final imgMatch = RegExp(r'!\[([^\]]*)\]\(([^)]+)\)').firstMatch(line);
      if (imgMatch != null) {
        final path = imgMatch.group(2)!;
        widgets.add(Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              path,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 120,
                color: scheme.surfaceContainerHighest,
                alignment: Alignment.center,
                child: Text(
                  '图片未找到：$path',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
          ),
        ));
        continue;
      }

      // 普通行（含链接/加粗）
      widgets.add(Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: _buildRichLine(line, theme),
      ));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  /// 渲染一行富文本：**加粗** + [链接](url)
  Widget _buildRichLine(String line, ThemeData theme) {
    // 含链接的行交给 LinkText（支持 [文字](url) 与裸 URL 点击）
    if (RegExp(r'\[[^\]]+\]\([^)]+\)|https?://').hasMatch(line)) {
      return LinkText(text: line, style: theme.textTheme.bodyMedium);
    }
    // 仅加粗解析
    final boldReg = RegExp(r'\*\*([^*]+)\*\*');
    final spans = <TextSpan>[];
    var idx = 0;
    for (final m in boldReg.allMatches(line)) {
      if (m.start > idx) {
        spans.add(TextSpan(text: line.substring(idx, m.start)));
      }
      spans.add(TextSpan(
        text: m.group(1),
        style: const TextStyle(fontWeight: FontWeight.w700),
      ));
      idx = m.end;
    }
    if (idx < line.length) {
      spans.add(TextSpan(text: line.substring(idx)));
    }
    return Text.rich(
      TextSpan(style: theme.textTheme.bodyMedium, children: spans),
    );
  }
}
