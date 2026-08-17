import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// 解析富文本：支持 Markdown 行内链接 `[文字](url)` 与裸 URL `https://...`
///
/// 返回可点击的 InlineSpan 列表；点击链接跳转系统浏览器。
List<InlineSpan> buildLinkSpans(
  String text, {
  required TextStyle? style,
  required TextStyle? linkStyle,
}) {
  final spans = <InlineSpan>[];
  // Markdown 链接： [文字](url)
  final mdReg = RegExp(r'\[([^\]]+)\]\(([^)]+)\)');
  // 裸 URL： http(s)://...
  final urlReg = RegExp(r'https?://[^\s)\]>,，。；;]+');

  var lastEnd = 0;
  for (final m in mdReg.allMatches(text)) {
    if (m.start > lastEnd) {
      spans.addAll(_plainOrLink(text.substring(lastEnd, m.start), urlReg, style, linkStyle));
    }
    final label = m.group(1)!;
    final url = m.group(2)!;
    spans.add(TextSpan(
      text: label,
      style: linkStyle,
      recognizer: _TapLinkRecognizer(url),
    ));
    lastEnd = m.end;
  }
  if (lastEnd < text.length) {
    spans.addAll(_plainOrLink(text.substring(lastEnd), urlReg, style, linkStyle));
  }
  return spans;
}

List<InlineSpan> _plainOrLink(
  String plain,
  RegExp urlReg,
  TextStyle? style,
  TextStyle? linkStyle,
) {
  final spans = <InlineSpan>[];
  var lastEnd = 0;
  for (final m in urlReg.allMatches(plain)) {
    if (m.start > lastEnd) {
      spans.add(TextSpan(text: plain.substring(lastEnd, m.start), style: style));
    }
    final url = m.group(0)!;
    spans.add(TextSpan(
      text: url,
      style: linkStyle,
      recognizer: _TapLinkRecognizer(url),
    ));
    lastEnd = m.end;
  }
  if (lastEnd < plain.length) {
    spans.add(TextSpan(text: plain.substring(lastEnd), style: style));
  }
  return spans;
}

class _TapLinkRecognizer extends TapGestureRecognizer {
  final String url;
  _TapLinkRecognizer(this.url) {
    onTap = () => launchUrl(
          Uri.parse(url.startsWith('http') ? url : 'https://$url'),
          mode: LaunchMode.externalApplication,
        );
  }
}

/// 可点击链接文本组件
class LinkText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextStyle? linkStyle;
  final int? maxLines;
  const LinkText({
    super.key,
    required this.text,
    this.style,
    this.linkStyle,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = style ?? Theme.of(context).textTheme.bodyMedium;
    final link = linkStyle ??
        base?.copyWith(
          color: scheme.primary,
          fontWeight: FontWeight.w600,
          decoration: TextDecoration.underline,
          decorationColor: scheme.primary,
        );
    return Text.rich(
      TextSpan(children: buildLinkSpans(text, style: base, linkStyle: link)),
      maxLines: maxLines,
      overflow: maxLines != null ? TextOverflow.ellipsis : null,
    );
  }
}
