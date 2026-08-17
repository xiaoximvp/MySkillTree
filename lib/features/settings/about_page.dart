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
      appBar: AppBar(title: Text('ℹ️ ${l10n.setAbout}'), centerTitle: true),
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
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 8, bottom: 4),
            child: Text(
              line.substring(4),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: scheme.primary,
              ),
            ),
          ),
        );
        continue;
      }
      if (line.startsWith('## ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 6),
            child: Text(
              line.substring(3),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        );
        continue;
      }
      if (line.startsWith('# ')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              line.substring(2),
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
        continue;
      }

      // HTML <div> 块：收集块内所有 <img> 并排显示（如 3 张图并排）
      if (line.trim().startsWith('<div')) {
        final imgPaths = <String>[];
        final srcRe = RegExp("src=[\"']([^\"']+)[\"']");
        while (i < lines.length) {
          final l = lines[i];
          final imgs = srcRe.allMatches(l);
          imgPaths.addAll(imgs.map((m) => m.group(1)!));
          if (l.contains('</div>')) break;
          i++;
        }
        if (imgPaths.isNotEmpty) {
          widgets.add(
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: _buildImages(imgPaths, scheme, theme),
            ),
          );
        }
        continue;
      }

      // 图片：支持 `![alt](path)` 与 HTML `<img src="path">`
      // 一行内多张图片自动并排显示（3 张图并排就写在同一行）
      final mdImages = RegExp(r'!\[([^\]]*)\]\(([^)]+)\)')
          .allMatches(line)
          .toList();
      final htmlImages = RegExp("src=[\"']([^\"']+)[\"']")
          .allMatches(line)
          .toList();
      if (mdImages.isNotEmpty || htmlImages.isNotEmpty) {
        final paths = <String>[
          ...mdImages.map((m) => m.group(2)!),
          ...htmlImages.map((m) => m.group(1)!),
        ];
        widgets.add(
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: _buildImages(paths, scheme, theme),
          ),
        );
        continue;
      }

      // 普通行（含链接/加粗）
      widgets.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: _buildRichLine(line, theme),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }

  /// 渲染一行图片：单张占整行；多张并排（每张等高，宽度均分）
  /// 支持本地 asset 路径与网络图片（http/https）
  Widget _buildImages(List<String> paths, ColorScheme scheme, ThemeData theme) {
    Widget buildImg(String path, {double? height}) {
      final isNetwork =
          path.startsWith('http://') || path.startsWith('https://');
      final image = isNetwork
          ? Image.network(
              path,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  _imgError(path, height, scheme, theme),
            )
          : Image.asset(
              path,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  _imgError(path, height, scheme, theme),
            );
      return ClipRRect(borderRadius: BorderRadius.circular(12), child: image);
    }

    if (paths.length <= 1) {
      return buildImg(paths.isEmpty ? '' : paths.first);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < paths.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(child: buildImg(paths[i], height: 110)),
        ],
      ],
    );
  }

  Widget _imgError(
    String path,
    double? height,
    ColorScheme scheme,
    ThemeData theme,
  ) {
    return Container(
      height: height ?? 120,
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Text('图片未找到：$path', style: theme.textTheme.bodySmall),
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
      spans.add(
        TextSpan(
          text: m.group(1),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      );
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
