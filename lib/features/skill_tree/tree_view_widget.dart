import 'package:flutter/material.dart';

import '../../data/models/skill_node.dart';
import 'tree_painter.dart';

/// 树形图视图：InteractiveViewer 缩放平移 + CustomPaint 绘制
class TreeViewWidget extends StatefulWidget {
  final List<SkillNode> nodes;
  final List<SkillNode> roots;
  final bool isHumanTree;
  final bool isDark;
  final void Function(SkillNode node)? onNodeTap;
  final void Function(SkillNode node)? onNodeLongPress;
  final double? rowHeight;

  /// 排序模式选中的节点 ID（高亮显示）
  final Set<String> selectedIds;

  const TreeViewWidget({
    super.key,
    required this.nodes,
    required this.roots,
    required this.isHumanTree,
    this.isDark = false,
    this.onNodeTap,
    this.onNodeLongPress,
    this.rowHeight,
    this.selectedIds = const {},
  });

  @override
  State<TreeViewWidget> createState() => _TreeViewWidgetState();
}

class _TreeViewWidgetState extends State<TreeViewWidget> {
  late TreeLayout _layout;
  final _controller = TransformationController();

  @override
  void initState() {
    super.initState();
    _layout = _computeLayout();
    // 初始缩放：适配屏幕
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fitToView();
    });
  }

  @override
  void didUpdateWidget(covariant TreeViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.nodes != widget.nodes || oldWidget.roots != widget.roots) {
      _layout = _computeLayout();
    }
  }

  TreeLayout _computeLayout() {
    return SkillTreePainter.computeLayout(
      widget.nodes,
      widget.roots,
      TreePaintConfig(rowHeight: widget.rowHeight ?? 108),
    );
  }

  void _fitToView() {
    if (!mounted) return;
    final contextSize = context.size;
    if (contextSize == null) return;
    final w = contextSize.width - 48;
    final lw = _layout.size.width;
    final lh = _layout.size.height;
    if (lw <= 0 || lh <= 0) return;
    final scale = (w / lw).clamp(0.35, 1.2).toDouble();
    _controller.value = Matrix4.identity()
      ..translateByDouble(
        (contextSize.width - lw * scale) / 2,
        (contextSize.height - lh * scale) / 2,
        0,
        1,
      )
      ..scaleByDouble(scale, scale, 1, 1);
  }

  /// 命中检测：返回点击位置命中的节点
  SkillNode? _hitTest(Offset local) {
    final config = TreePaintConfig(rowHeight: widget.rowHeight ?? 108);
    for (final node in widget.nodes) {
      final pos = _layout.positions[node.nodeId];
      if (pos == null) continue;
      if (local.dx >= pos.dx &&
          local.dx <= pos.dx + config.nodeWidth &&
          local.dy >= pos.dy &&
          local.dy <= pos.dy + config.nodeHeight) {
        return node;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final painter = SkillTreePainter(
      nodes: widget.nodes,
      layout: _layout,
      config: TreePaintConfig(
        isDark: widget.isDark,
        rowHeight: widget.rowHeight ?? 108,
      ),
      isHumanTree: widget.isHumanTree,
      selectedIds: widget.selectedIds,
    );

    return InteractiveViewer(
      transformationController: _controller,
      minScale: 0.3,
      maxScale: 3.0,
      // constrained:false 让 child 使用自身尺寸（树画布尺寸），
      // 否则画布被压缩到视口大小，导致放大后无法平移
      constrained: false,
      boundaryMargin: const EdgeInsets.all(400),
      clipBehavior: Clip.hardEdge,
      child: GestureDetector(
        onTapUp: (details) {
          final hit = _hitTest(details.localPosition);
          if (hit != null) widget.onNodeTap?.call(hit);
        },
        onLongPressStart: (details) {
          final hit = _hitTest(details.localPosition);
          if (hit != null) widget.onNodeLongPress?.call(hit);
        },
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size(_layout.size.width, _layout.size.height),
            painter: painter,
          ),
        ),
      ),
    );
  }
}
