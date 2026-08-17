import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/services/ai_service.dart';

/// AI 深度分析对话框
class AiAnalysisDialog extends ConsumerStatefulWidget {
  const AiAnalysisDialog({super.key});

  @override
  ConsumerState<AiAnalysisDialog> createState() => _AiAnalysisDialogState();
}

class _AiAnalysisDialogState extends ConsumerState<AiAnalysisDialog> {
  bool _loading = false;
  String? _error;
  String? _comment;

  @override
  void initState() {
    super.initState();
    // 延迟到首帧构建后再执行，避免 initState 内 setState 抛异常
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _analyze();
    });
  }

  Future<void> _analyze() async {
    final l10n = AppLocalizations.of(context);
    final repo = ProfileRepository.instance;

    if (!AIService.instance.hasApiKey) {
      setState(() => _error = l10n.profileAiNeedKey);
      return;
    }
    if (!await AIService.instance.hasNetwork()) {
      setState(() => _error = l10n.setNeedNetwork);
      return;
    }
    final summary = repo.buildSkillSummaryForAi();
    if (summary.contains('暂无已点亮技能')) {
      setState(() => _error = l10n.profileAiNeedLit);
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final profile = repo.getOrCreate();
      final content = await AIService.instance.chat([
        {
          'role': 'system',
          'content':
              '你是一位个人成长教练。根据用户技能清单分析其综合能力，只输出JSON：'
              '{"scores":{"logic":0,"creativity":0,"execution":0,"communication":0,"focus":0},'
              '"comment":"30字内中文评语"}。scores 范围 0-100。不要输出其他内容。',
        },
        {
          'role': 'user',
          'content':
              '用户简介：${profile.bio.isNotEmpty ? profile.bio : "（未填写）"}\n'
              '技能清单：\n$summary',
        },
      ]);
      final json = AIService.extractJson(content);
      if (json == null) {
        setState(() {
          _error = l10n.skillAiFailed;
          _loading = false;
        });
        return;
      }
      final scores = json['scores'];
      if (scores is! Map) {
        setState(() {
          _error = l10n.skillAiFailed;
          _loading = false;
        });
        return;
      }
      // 解析五维
      final values = <String, double>{};
      const keys = [
        'logic',
        'creativity',
        'execution',
        'communication',
        'focus',
      ];
      for (final k in keys) {
        values[k] = ((scores[k] as num?)?.toDouble() ?? 0).clamp(0, 100);
      }
      profile.setRadar(values, source: 'ai');
      profile.aiComment = (json['comment'] as String?) ?? '';
      repo.save(profile);
      setState(() {
        _comment = profile.aiComment;
        _loading = false;
      });
      ref.read(profileVersionProvider.notifier).state++;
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text('🧠 ${l10n.profileAiAnalysis}'),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_loading) ...[
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 12),
              Center(child: Text(l10n.profileAiAnalyzing)),
            ] else if (_error != null) ...[
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: _analyze,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ] else if (_comment != null) ...[
              Text(
                '${l10n.profileAiComment}:',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              Text(_comment!, style: Theme.of(context).textTheme.bodyLarge),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('⚡', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 4),
                  Text(
                    l10n.profileRadarSourceAi,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.close),
        ),
      ],
    );
  }
}
