import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/constants/node_icons.dart';
import '../../core/providers.dart';
import '../../core/utils/json_utils.dart';
import '../../data/repositories/skill_repository.dart';
import '../../data/services/ai_service.dart';
import '../../widgets/common/common_widgets.dart';

/// AI 生成技能树模板对话框
/// 输入提示词 → 调 AI → 解析 JSON → 渲染为可编辑树 → 确认后存入个人树
class AiTemplateDialog extends ConsumerStatefulWidget {
  const AiTemplateDialog({super.key});

  @override
  ConsumerState<AiTemplateDialog> createState() => _AiTemplateDialogState();
}

class _AiTemplateDialogState extends ConsumerState<AiTemplateDialog> {
  final _promptCtrl = TextEditingController();
  bool _loading = false;
  List<Map<String, dynamic>>? _previewNodes;
  String? _error;

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  Future<void> _generate() async {
    final l10n = AppLocalizations.of(context);
    final prompt = _promptCtrl.text.trim();
    if (prompt.isEmpty) return;
    if (!AIService.instance.hasApiKey) {
      showSnack(context, l10n.skillAiNeedKey);
      return;
    }
    if (!await AIService.instance.hasNetwork()) {
      showSnack(context, l10n.setNeedNetwork);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final content = await AIService.instance.chat([
        {
          'role': 'system',
          'content':
              '你是一位资深职业规划师。请根据用户需求生成技能树，只输出JSON，格式：'
              '{"name":"根技能名","icon":"code","description":"简短说明","studyAdvice":"学习建议1-2句","children":[{"name":"子技能1","icon":"book","description":"","studyAdvice":"","children":[]}]}。'
              'icon 从这些值里选最贴切的一个：code,computer,book,palette,music_note,photo_camera,science,fitness_center,business_center,language,home,favorite,star,rocket_launch,psychology,brush,build,school,work,gavel,restaurant,flight,directions_car,eco,attach_money,campaign,movie,smart_toy,design_services,translate,trending_up。'
              'description 一句话说明该技能，studyAdvice 一句话学习建议。不要输出任何解释文字。'
        },
        {'role': 'user', 'content': prompt},
      ]);
      final json = AIService.extractJson(content);
      if (json == null || json['name'] == null) {
        setState(() {
          _error = l10n.skillAiFailed;
          _loading = false;
        });
        return;
      }
      final root = <Map<String, dynamic>>[json];
      final flat = JsonUtils.flattenTree(root, level: 0);
      // 给节点分配颜色（循环 8 色）并校验图标名
      for (var i = 0; i < flat.length; i++) {
        flat[i]['colorValue'] = (i % 8) + 1;
        final ic = flat[i]['icon'];
        if (ic is! String || !NodeIcons.popular.containsKey(ic)) {
          flat[i]['icon'] = 'code';
        }
      }
      setState(() {
        _previewNodes = flat;
        _loading = false;
      });
    } on AIServiceException catch (e) {
      setState(() {
        _error = e.message;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = l10n.skillAiFailed;
        _loading = false;
      });
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final nodes = _previewNodes;
    if (nodes == null || nodes.isEmpty) return;
    final ok = await showConfirmDialog(
      context,
      title: l10n.skillAiSaveTitle,
      message: '${l10n.skillAiParsed}\n${nodes.length} 个节点',
      confirmText: l10n.confirm,
    );
    if (!ok) return;
    SkillRepository.instance.importNodes(nodes);
    ref.read(skillVersionProvider.notifier).state++;
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.skillAiGenerateTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _promptCtrl,
                autofocus: true,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: l10n.skillAiGenerateHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                )
              else if (_previewNodes != null)
                _buildPreview(l10n),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        if (_previewNodes != null)
          FilledButton(
            onPressed: _save,
            child: Text(l10n.save),
          )
        else
          FilledButton(
            onPressed: _loading ? null : _generate,
            child: Text(_loading ? l10n.skillAiGenerating : l10n.skillAiGenerateBtn),
          ),
      ],
    );
  }

  Widget _buildPreview(AppLocalizations l10n) {
    final nodes = _previewNodes!;
    final roots = nodes.where((n) => n['parentId'] == null).toList();
    return Container(
      constraints: const BoxConstraints(maxHeight: 260),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.skillAiParsed,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            for (final root in roots) _buildPreviewNode(root, nodes, 0),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewNode(
    Map<String, dynamic> node,
    List<Map<String, dynamic>> all,
    int depth,
  ) {
    final children =
        all.where((n) => n['parentId'] == node['nodeId']).toList();
    return Padding(
      padding: EdgeInsets.only(left: depth * 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Text(
              '${depth == 0 ? '🌳' : (depth == 1 ? '📁' : '•')} ${node['name']}',
              style: const TextStyle(fontSize: 13),
            ),
          ),
          for (final c in children) _buildPreviewNode(c, all, depth + 1),
        ],
      ),
    );
  }
}
