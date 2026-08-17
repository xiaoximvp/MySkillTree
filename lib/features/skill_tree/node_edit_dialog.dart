import 'package:flutter/material.dart';

import '../../core/constants/node_icons.dart';
import '../../core/l10n/generated/app_localizations.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/skill_node.dart';

/// 节点编辑对话框（新增/编辑）
///
/// 只关心「名称 + 上下级关系」；图标从热门 Material 图标里选（颜色跟随节点色），
/// 颜色从 8 色板里选；分类自动继承父级大类。
class NodeEditDialog extends StatefulWidget {
  final SkillNode? node;
  final bool isRoot;
  const NodeEditDialog({super.key, this.node, this.isRoot = false});

  @override
  State<NodeEditDialog> createState() => _NodeEditDialogState();
}

class _NodeEditDialogState extends State<NodeEditDialog> {
  late final TextEditingController _nameCtrl;
  String? _icon; // Material 图标名
  int _colorIdx = 0; // 0=默认 1-8=色板

  @override
  void initState() {
    super.initState();
    final n = widget.node;
    _nameCtrl = TextEditingController(text: n?.name ?? '');
    _icon = n?.icon;
    _colorIdx = n?.colorValue ?? 0;
    if (_colorIdx < 0 || _colorIdx > AppPalette.nodeColors.length) {
      _colorIdx = 0;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = widget.node != null;
    final scheme = Theme.of(context).colorScheme;
    final selectedColor = _colorIdx == 0
        ? AppPalette.primary
        : AppPalette.nodeColors[_colorIdx - 1];

    return AlertDialog(
      title: Text(isEdit
          ? l10n.edit
          : (widget.isRoot ? l10n.skillAddRoot : l10n.skillAddChild)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 名称
            TextField(
              controller: _nameCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.skillNodeName,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            // 颜色选择
            Text(
              l10n.skillNodeColor,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (var i = 0; i <= AppPalette.nodeColors.length; i++)
                  GestureDetector(
                    onTap: () => setState(() => _colorIdx = i),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == 0
                            ? AppPalette.primary
                            : AppPalette.nodeColors[i - 1],
                        border: _colorIdx == i
                            ? Border.all(color: scheme.onSurface, width: 2.5)
                            : null,
                      ),
                      child: _colorIdx == i
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            // 图标选择（Material 图标，tint 当前颜色）
            Text(
              l10n.skillNodeIcon,
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final entry in NodeIcons.popular.entries)
                  InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => setState(() => _icon = entry.key),
                    child: Container(
                      width: 36,
                      height: 36,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _icon == entry.key
                            ? selectedColor.withValues(alpha: 0.18)
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                        border: _icon == entry.key
                            ? Border.all(color: selectedColor, width: 1.5)
                            : null,
                      ),
                      child: Icon(
                        entry.value,
                        size: 22,
                        color: _icon == entry.key ? selectedColor : scheme.outline,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            // 清除图标
            if (_icon != null)
              TextButton.icon(
                onPressed: () => setState(() => _icon = null),
                icon: const Icon(Icons.clear, size: 16),
                label: Text(l10n.skillClearIcon),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            final name = _nameCtrl.text.trim();
            if (name.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请输入技能名称')),
              );
              return;
            }
            Navigator.pop(context, {
              'name': name,
              'icon': _icon,
              'colorValue': _colorIdx,
            });
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// 显示节点编辑对话框
Future<Map<String, dynamic>?> showNodeEditDialog(
  BuildContext context, {
  SkillNode? node,
  bool isRoot = false,
}) {
  return showDialog<Map<String, dynamic>>(
    context: context,
    builder: (_) => NodeEditDialog(node: node, isRoot: isRoot),
  );
}
