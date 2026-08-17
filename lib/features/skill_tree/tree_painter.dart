import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/constants/node_icons.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/skill_node.dart';

/// 树节点布局结果
class TreeLayout {
  final Map<String, Offset> positions;
  final Size size;
  const TreeLayout({required this.positions, required this.size});
}

/// 树形图绘制参数
class TreePaintConfig {
  /// 水平间距（每层）
  final double hGap;

  /// 垂直间距（每行）
  final double rowHeight;

  /// 节点尺寸（圆形 + 矩形框）
  final double nodeWidth;
  final double nodeHeight;

  /// 圆形节点直径
  final double circleRadius;

  final bool isDark;

  const TreePaintConfig({
    this.hGap = 150,
    this.rowHeight = 108,
    this.nodeWidth = 72,
    this.nodeHeight = 88,
    this.circleRadius = 26,
    this.isDark = false,
  });
}

/// 树形图 CustomPainter：递归布局 + 连线 + 节点绘制
///
/// 布局算法（紧凑树形）：
/// 1. 后序 DFS 遍历，叶子节点按顺序分配叶序号 leafIndex
/// 2. 节点 y = 子节点 y 的均值（叶子 = leafIndex * rowHeight）
/// 3. 节点 x = level * hGap
class SkillTreePainter extends CustomPainter {
  final List<SkillNode> nodes;
  final TreeLayout layout;
  final TreePaintConfig config;

  /// 人类树模式（只读展示）
  final bool isHumanTree;

  /// 排序模式选中的节点（高亮显示）
  final Set<String> selectedIds;

  /// 点击回调
  final void Function(SkillNode node)? onNodeTap;

  SkillTreePainter({
    required this.nodes,
    required this.layout,
    this.config = const TreePaintConfig(),
    this.isHumanTree = false,
    this.selectedIds = const {},
    this.onNodeTap,
  }) : super(repaint: null);

  static Map<String, SkillNode> _nodeMap(List<SkillNode> nodes) {
    return {for (final n in nodes) n.nodeId: n};
  }

  /// 计算布局
  static TreeLayout computeLayout(
    List<SkillNode> allNodes,
    List<SkillNode> roots,
    TreePaintConfig config,
  ) {
    final children = <String?, List<SkillNode>>{};
    for (final n in allNodes) {
      children.putIfAbsent(n.parentId, () => []).add(n);
    }
    for (final list in children.values) {
      list.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    }

    final positions = <String, Offset>{};
    var leafIndex = 0;

    // 后序 DFS：返回子树底部 y 坐标
    double dfs(SkillNode node) {
      final kids = children[node.nodeId] ?? const <SkillNode>[];
      double y;
      if (kids.isEmpty) {
        y = leafIndex * config.rowHeight;
        leafIndex++;
      } else {
        double sum = 0;
        for (final k in kids) {
          sum += dfs(k);
        }
        y = sum / kids.length;
      }
      positions[node.nodeId] = Offset(node.level * config.hGap, y);
      return y;
    }

    for (final root in roots) {
      dfs(root);
    }

    // 计算整体尺寸
    double maxX = 0, maxY = 0;
    positions.forEach((_, pos) {
      maxX = math.max(maxX, pos.dx + config.nodeWidth);
      maxY = math.max(maxY, pos.dy + config.nodeHeight);
    });
    if (positions.isEmpty) {
      return const TreeLayout(positions: {}, size: Size(400, 400));
    }
    return TreeLayout(
      positions: positions,
      size: Size(maxX + config.hGap, maxY + config.rowHeight / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final edgeColor = config.isDark
        ? AppPalette.treeEdgeDark
        : AppPalette.treeEdge;
    final edgePaint = Paint()
      ..color = edgeColor
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    // 第一遍：连线（父矩形右侧 → 子圆形左侧）
    for (final node in nodes) {
      if (node.parentId == null) continue;
      final parentPos = layout.positions[node.parentId];
      final childPos = layout.positions[node.nodeId];
      if (parentPos == null || childPos == null) continue;

      // 父节点矩形框的垂直中心（矩形在圆形下方）
      final parentRectCenterY =
          parentPos.dy + config.circleRadius * 2 + 4 + _rectHeight / 2;
      final p1 = Offset(parentPos.dx + config.nodeWidth, parentRectCenterY);
      final p2 = Offset(
        childPos.dx,
        childPos.dy + config.circleRadius, // 子圆形中心
      );
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..quadraticBezierTo(
          (p1.dx + p2.dx) / 2,
          p1.dy,
          (p1.dx + p2.dx) / 2,
          p2.dy,
        )
        ..lineTo(p2.dx, p2.dy);
      canvas.drawPath(path, edgePaint);
    }

    // 第二遍：节点
    for (final node in nodes) {
      final pos = layout.positions[node.nodeId];
      if (pos == null) continue;
      _drawNode(canvas, node, pos, size);
    }
  }

  /// 节点主色（colorValue 1-8 → nodeColors；0 → 默认靛蓝）
  Color _nodeColor(SkillNode node) {
    final idx = node.colorValue;
    if (idx >= 1 && idx <= AppPalette.nodeColors.length) {
      return AppPalette.nodeColors[idx - 1];
    }
    return AppPalette.primary;
  }

  /// 矩形框高度（圆形下方）
  double get _rectHeight => config.nodeHeight - config.circleRadius * 2 - 4;

  void _drawNode(Canvas canvas, SkillNode node, Offset pos, Size size) {
    final color = _nodeColor(node);
    final circleCenter = Offset(
      pos.dx + config.nodeWidth / 2,
      pos.dy + config.circleRadius,
    );
    final r = config.circleRadius;

    final bool lit = node.isLit;
    final bool dark = config.isDark;

    // ---- 圆形节点（放图标）----
    final circleFill = Paint()
      ..color = lit ? color : (dark ? const Color(0xFF1F2937) : Colors.white);
    canvas.drawCircle(circleCenter, r, circleFill);

    final circleBorder = Paint()
      ..color = lit
          ? color
          : (dark
                ? Colors.white.withValues(alpha: 0.18)
                : Colors.black.withValues(alpha: 0.12))
      ..style = PaintingStyle.stroke
      ..strokeWidth = lit ? 2.5 : 1.4;
    canvas.drawCircle(circleCenter, r, circleBorder);

    // 排序模式选中高亮：金色外圈
    if (selectedIds.contains(node.nodeId)) {
      canvas.drawCircle(
        circleCenter,
        r + 5,
        Paint()
          ..color = AppPalette.secondary
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }

    // 图标：Material 图标（tint）或 emoji
    final iconData = NodeIcons.resolve(node.icon);
    if (iconData != null) {
      final iconColor = lit
          ? Colors.white
          : (dark ? Colors.white.withValues(alpha: 0.55) : Colors.black38);
      final icon = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(iconData.codePoint),
          style: TextStyle(
            fontSize: r * 1.0,
            color: iconColor,
            fontFamily: iconData.fontFamily,
            package: iconData.fontPackage,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      icon.paint(
        canvas,
        Offset(
          circleCenter.dx - icon.width / 2,
          circleCenter.dy - icon.height / 2,
        ),
      );
    } else if (node.icon != null && node.icon!.isNotEmpty) {
      final emoji = TextPainter(
        text: TextSpan(
          text: node.icon,
          style: TextStyle(fontSize: r * 0.95),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      emoji.paint(
        canvas,
        Offset(
          circleCenter.dx - emoji.width / 2,
          circleCenter.dy - emoji.height / 2,
        ),
      );
    }

    // ---- 矩形框（名称），紧贴圆形下方 ----
    final rectTop = pos.dy + config.circleRadius * 2 + 4;
    final rectHeight = _rectHeight;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(pos.dx, rectTop, config.nodeWidth, rectHeight),
      const Radius.circular(8),
    );

    final rectFill = Paint()
      ..color = lit
          ? color.withValues(alpha: 0.16)
          : (dark
                ? Colors.white.withValues(alpha: 0.06)
                : Colors.black.withValues(alpha: 0.04));
    canvas.drawRRect(rect, rectFill);

    final rectBorder = Paint()
      ..color = lit
          ? color.withValues(alpha: 0.55)
          : (dark
                ? Colors.white.withValues(alpha: 0.15)
                : Colors.black.withValues(alpha: 0.10))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawRRect(rect, rectBorder);

    // 名称文字
    final textColor = dark ? Colors.white : (lit ? color : Colors.black87);
    final tp = TextPainter(
      text: TextSpan(
        text: _truncate(node.name, 4),
        style: TextStyle(
          fontSize: 11,
          fontWeight: lit ? FontWeight.w700 : FontWeight.w500,
          color: textColor,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: config.nodeWidth - 8);
    tp.paint(
      canvas,
      Offset(
        pos.dx + (config.nodeWidth - tp.width) / 2,
        rectTop + (rectHeight - tp.height) / 2,
      ),
    );

    // 测试定级闪电角标
    if (node.isTestBased && lit) {
      final tp2 = TextPainter(
        text: const TextSpan(text: '⚡', style: TextStyle(fontSize: 11)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp2.paint(
        canvas,
        Offset(circleCenter.dx + r - 2, circleCenter.dy - r + 2),
      );
    }

    // 人类树模式下的借用状态小标记
    if (isHumanTree && node.inPersonalTree) {
      final tp3 = TextPainter(
        text: TextSpan(
          text: '★',
          style: TextStyle(
            fontSize: 12,
            color: AppPalette.secondary,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp3.paint(
        canvas,
        Offset(pos.dx + config.nodeWidth - tp3.width - 6, pos.dy + 2),
      );
    }
  }

  String _truncate(String s, int maxChars) {
    if (s.characters.length <= maxChars) return s;
    return '${s.characters.take(maxChars)}…';
  }

  /// 生成虚线路径
  Path _dashPath(Path source, double dashLength) {
    final result = Path();
    for (final metric in source.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        result.addPath(
          metric.extractPath(distance, distance + dashLength),
          Offset.zero,
        );
        distance += dashLength * 2;
      }
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant SkillTreePainter oldDelegate) {
    // 始终重绘：节点点亮/颜色/图标变化能立即反映（树规模小，性能无压力）
    return true;
  }
}
