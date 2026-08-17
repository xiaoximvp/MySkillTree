import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../data/models/skill_node.dart';
import '../../data/repositories/daily_log_repository.dart';
import '../../data/repositories/skill_repository.dart';
import '../../widgets/common/common_widgets.dart';
import '../../widgets/level_badge.dart';
import '../../widgets/link_text.dart';
import 'node_edit_dialog.dart';

/// 节点详情 BottomSheet：定级（双轨）/ 借用 / 编辑 / 删除 / 添加子节点
/// 返回 true 表示数据发生了变化（调用方刷新）
class NodeDetailSheet extends StatefulWidget {
  final SkillNode node;
  final bool isHumanTree; // 人类树节点为只读 + 借用

  const NodeDetailSheet({
    super.key,
    required this.node,
    required this.isHumanTree,
  });

  @override
  State<NodeDetailSheet> createState() => _NodeDetailSheetState();
}

class _NodeDetailSheetState extends State<NodeDetailSheet> {
  late SkillNode _node = widget.node;

  final _repo = SkillRepository.instance;
  final _dailyLog = DailyLogRepository.instance;

  void _refresh() {
    final fresh = _repo.getByNodeId(_node.nodeId);
    if (fresh != null) setState(() => _node = fresh);
  }

  void _recordChange(String action, int level) {
    _dailyLog.addChange(DateTime.now(), {
      'time':
          '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
      'nodeId': _node.nodeId,
      'name': _node.name,
      'action': action,
      'level': level,
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isLit = _node.isLit;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // 标题行
            Row(
              children: [
                Text(_node.icon ?? '📌', style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _node.name,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                LevelBadge(
                  level: isLit ? _node.effectiveLevel : 0,
                  isTestBased: _node.isTestBased,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _node.category ?? '—',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: scheme.outline),
            ),
            const SizedBox(height: 16),

            // 技能说明 + 学习建议（人类树只读，个人树可编辑）
            _buildInfoSection(context, editable: !widget.isHumanTree),

            // 定级区（个人树节点）
            if (!widget.isHumanTree) _buildRatingSection(context),

            // 操作按钮
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (widget.isHumanTree)
                  _actionButton(
                    icon: Icons.add_to_home_screen_outlined,
                    label: _node.inPersonalTree
                        ? l10n.skillBorrowed
                        : l10n.skillBorrow,
                    enabled: !_node.inPersonalTree,
                    onPressed: _borrow,
                  )
                else ...[
                  _actionButton(
                    icon: Icons.add_circle_outline,
                    label: l10n.skillAddChild,
                    onPressed: _addChild,
                  ),
                  _actionButton(
                    icon: Icons.edit_outlined,
                    label: l10n.edit,
                    onPressed: _edit,
                  ),
                  _actionButton(
                    icon: Icons.delete_outline,
                    label: l10n.delete,
                    danger: true,
                    onPressed: _delete,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 技能说明 + 学习建议区（支持链接点击；editable=false 时只读）
  Widget _buildInfoSection(BuildContext context, {bool editable = true}) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final desc = _node.description?.trim() ?? '';
    final advice = _node.studyAdvice?.trim() ?? '';
    if (desc.isEmpty && advice.isEmpty) {
      if (!editable) return const SizedBox.shrink();
      // 空状态：引导添加
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: OutlinedButton.icon(
          icon: const Icon(Icons.edit_note_outlined, size: 18),
          label: Text(l10n.skillEditInfo),
          onPressed: () => _editInfo(),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (desc.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.description_outlined, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    l10n.skillDescription,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (editable) ...[
                    const Spacer(),
                    InkWell(
                      onTap: () => _editInfo(),
                      child: const Icon(Icons.edit_outlined, size: 16),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              LinkText(text: desc, maxLines: 6),
              const SizedBox(height: 10),
            ],
            if (advice.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.school_outlined, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    l10n.skillStudyAdvice,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  if (editable && desc.isEmpty) ...[
                    const Spacer(),
                    InkWell(
                      onTap: () => _editInfo(),
                      child: const Icon(Icons.edit_outlined, size: 16),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 6),
              LinkText(text: advice, maxLines: 8),
            ],
          ],
        ),
      ),
    );
  }

  /// 编辑技能说明 + 学习建议
  Future<void> _editInfo() async {
    final l10n = AppLocalizations.of(context);
    final descCtrl = TextEditingController(text: _node.description ?? '');
    final adviceCtrl = TextEditingController(text: _node.studyAdvice ?? '');
    final ok = await showDialog<bool>(
      context: context,
      // 限制对话框高度，避免键盘弹出后溢出/保存按钮被遮挡
      builder: (ctx) => AlertDialog(
        title: Text(l10n.skillEditInfo),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.72,
          maxWidth: 460,
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: descCtrl,
                maxLines: 4,
                minLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.skillDescription,
                  hintText: l10n.skillDescHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: adviceCtrl,
                maxLines: 4,
                minLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.skillStudyAdvice,
                  hintText: l10n.skillAdviceHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  l10n.skillLinkHint,
                  style: Theme.of(ctx).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(ctx).colorScheme.outline),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final desc = descCtrl.text.trim();
              final advice = adviceCtrl.text.trim();
              _repo.updateNode(
                _node.nodeId,
                description: desc.isEmpty ? null : desc,
                studyAdvice: advice.isEmpty ? null : advice,
              );
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (ok == true) {
      _refresh();
      if (mounted) showSnack(context, l10n.skillInfoSaved);
    }
  }

  Widget _buildRatingSection(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.skillRateTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        // 二态：点亮 / 未点亮
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            _node.isLit ? l10n.skillLit : l10n.skillUnlit,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: _node.isLit ? scheme.primary : null,
            ),
          ),
          subtitle: Text(
            _node.isLit ? l10n.skillLitHint : l10n.skillUnlitHint,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          value: _node.isLit,
          onChanged: (v) {
            if (v) {
              _repo.rateManually(_node.nodeId, 3); // 点亮 = 已掌握（熟练）
              _recordChange('lit', 3);
              _dailyLog.recordLit(DateTime.now(), 1);
            } else {
              _repo.unlight(_node.nodeId);
              _recordChange('unlit', 0);
            }
            _refresh();
            Navigator.pop(context, true);
          },
        ),
        const Divider(height: 24),
      ],
    );
  }

  Future<void> _testRate() async {
    final l10n = AppLocalizations.of(context);
    final level = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(l10n.skillTestBased),
        children: [
          for (var lv = 1; lv <= 4; lv++)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, lv),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Text('⚡', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 12),
                    Text(MasteryLevelNames[lv]),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    if (level == null) return;
    _repo.rateByTest(_node.nodeId, level);
    _recordChange('lit', level);
    _dailyLog.recordLit(DateTime.now(), 1);
    _refresh();
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _borrow() async {
    _repo.borrowNode(_node.nodeId);
    _refresh();
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _addChild() async {
    final result = await showNodeEditDialog(context);
    if (result == null) return;
    _repo.createNode(
      name: result['name'] as String,
      icon: result['icon'] as String?,
      parentId: _node.nodeId,
      category: _node.category,
      level: _node.level + 1,
      colorValue: result['colorValue'] as int? ?? 0,
    );
    _recordChange('create', 0);
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _edit() async {
    final result = await showNodeEditDialog(context, node: _node);
    if (result == null) return;
    _repo.updateNode(
      _node.nodeId,
      name: result['name'] as String,
      icon: result['icon'] as String?,
      colorValue: result['colorValue'] as int? ?? 0,
    );
    _refresh();
    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l10n.skillDeleteConfirmTitle,
      message: l10n.skillDeleteConfirmDesc,
    );
    if (!ok) return;
    _repo.deleteNodeWithChildren(_node.nodeId);
    _recordChange('delete', 0);
    if (mounted) Navigator.pop(context, true);
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
    bool enabled = true,
    bool danger = false,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final color = danger ? scheme.error : scheme.primary;
    return OutlinedButton.icon(
      onPressed: enabled ? onPressed : null,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: color,
        side: BorderSide(color: color.withValues(alpha: 0.4)),
      ),
    );
  }
}

const MasteryLevelNames = ['未定级', '了解', '熟悉', '熟练', '精通'];

/// 展示节点详情
Future<bool?> showNodeDetailSheet(
  BuildContext context, {
  required SkillNode node,
  required bool isHumanTree,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    builder: (_) => NodeDetailSheet(node: node, isHumanTree: isHumanTree),
  );
}
