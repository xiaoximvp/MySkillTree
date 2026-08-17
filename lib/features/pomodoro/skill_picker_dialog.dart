import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../data/models/skill_node.dart';
import '../../data/repositories/skill_repository.dart';
import '../../widgets/common/common_widgets.dart';

/// 技能选择对话框：启动番茄钟前可选择「进行中」的个人技能，也可不绑定
class SkillPickerDialog extends StatefulWidget {
  const SkillPickerDialog({super.key});

  /// 返回值约定：
  /// - SkillNode：选中技能
  /// - SkillPickerDialog.skipTag：选择「不绑定技能」
  /// - null：取消
  static const String skipTag = '__SKIP__';

  @override
  State<SkillPickerDialog> createState() => _SkillPickerDialogState();
}

class _SkillPickerDialogState extends State<SkillPickerDialog> {
  String _query = '';

  List<SkillNode> _getCandidates() {
    final repo = SkillRepository.instance;
    // 「进行中」= 个人树中尚未点亮的节点（进行中技能），含已点亮（可继续计时）
    final all = repo.getPersonalTreeNodes();
    final nodeMap = {for (final n in all) n.nodeId: n};
    // 叶子优先：有子节点的视为分类，不直接选择
    final hasChildren = all.any((n) => n.parentId != null && nodeMap.containsKey(n.parentId));
    final candidates = all.where((n) {
      // 优先叶子节点（无子节点）；若树为空则全选
      return !hasChildren || !nodeMap.containsKey(n.parentId);
    }).toList();
    // 已点亮的排后面（进行中优先）
    candidates.sort((a, b) {
      if (a.isLit != b.isLit) return a.isLit ? 1 : -1;
      return a.name.compareTo(b.name);
    });
    if (_query.isNotEmpty) {
      return candidates
          .where((n) => n.name.contains(_query) || (n.category ?? '').contains(_query))
          .toList();
    }
    return candidates;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final candidates = _getCandidates();

    return AlertDialog(
      title: Text(l10n.pomoSelectSkill),
      content: SizedBox(
        width: 400,
        height: 420,
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: l10n.search,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            // 不绑定技能
            ListTile(
              dense: true,
              leading: const Icon(Icons.free_breakfast_outlined),
              title: Text(
                l10n.pomoSkipSkill,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                l10n.pomoSkipSkillHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              onTap: () => Navigator.pop(context, SkillPickerDialog.skipTag),
            ),
            const Divider(height: 1),
            const SizedBox(height: 4),
            Expanded(
              child: candidates.isEmpty
                  ? EmptyState(
                      message: l10n.pomoNoSkill,
                      icon: Icons.school_outlined,
                    )
                  : ListView.separated(
                      itemCount: candidates.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final node = candidates[index];
                        return ListTile(
                          leading: Text(
                            node.icon ?? '📌',
                            style: const TextStyle(fontSize: 22),
                          ),
                          title: Text(node.name),
                          subtitle: Text(
                            node.category ?? '',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing: node.isLit
                              ? const Icon(Icons.check_circle,
                                  color: Colors.green, size: 18)
                              : null,
                          onTap: () => Navigator.pop(context, node),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
