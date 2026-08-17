import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/constants/app_constants.dart';
import '../../core/providers.dart';
import '../../data/repositories/pomodoro_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../data/repositories/skill_repository.dart';
import '../../data/services/ai_service.dart';
import '../../widgets/common/common_widgets.dart';
import '../settings/settings_page.dart';
import 'ai_analysis_dialog.dart';
import 'profile_edit_page.dart';
import 'radar_chart_widget.dart';

/// 我的页面：人物卡 + 五维雷达图 + 设置入口
class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _profileRepo = ProfileRepository.instance;

  @override
  Widget build(BuildContext context) {
    ref.watch(profileVersionProvider);
    ref.watch(skillVersionProvider);
    final l10n = AppLocalizations.of(context);
    final profile = _profileRepo.getOrCreate();

    final litCount = SkillRepository.instance.countLitNodes();
    final pomoCount = PomodoroRepository.instance.countCompleted();

    // 未使用 AI 时用本地公式：每次进入页面都重新计算并保存（技能变化即时反映）
    var radar = profile.radarValues;
    var radarSource = profile.radarSource;
    if (radarSource == 'local') {
      final computed = _profileRepo.computeLocalRadar();
      profile.setRadar(computed, source: 'local');
      _profileRepo.save(profile);
      radar = computed;
    }

    final dimensions = [
      l10n.profileRadarLogic,
      l10n.profileRadarCreativity,
      l10n.profileRadarExecution,
      l10n.profileRadarCommunication,
      l10n.profileRadarFocus,
    ];
    final values = [
      radar['logic'] ?? 0,
      radar['creativity'] ?? 0,
      radar['execution'] ?? 0,
      radar['communication'] ?? 0,
      radar['focus'] ?? 0,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('👤 ${l10n.tabProfile}'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 人物卡
          _buildProfileCard(context, l10n, profile, litCount, pomoCount),
          const SizedBox(height: 16),
          // 雷达图卡片
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '${l10n.profileRadar} 🛡️',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const Spacer(),
                      // 来源角标
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: profile.aiEnhanced
                              ? const Color(0x33F59E0B)
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (profile.aiEnhanced) ...[
                              const Text('⚡', style: TextStyle(fontSize: 12)),
                              const SizedBox(width: 2),
                            ],
                            Text(
                              profile.aiEnhanced
                                  ? l10n.profileAiEnhanced
                                  : l10n.profileFormula,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: profile.aiEnhanced
                                    ? const Color(0xFFB45309)
                                    : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  RadarChart(
                    dimensions: dimensions,
                    values: values,
                    aiEnhanced: profile.aiEnhanced,
                  ),
                  // AI 评语
                  if (profile.aiEnhanced && profile.aiComment.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      '💬 ${profile.aiComment}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openAiAnalysis(l10n),
                          icon: const Icon(Icons.auto_awesome, size: 18),
                          label: Text(l10n.profileAiAnalysis),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showDetails(l10n, dimensions, values),
                          icon: const Icon(Icons.analytics_outlined, size: 18),
                          label: Text(l10n.profileViewDetails),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // 统计
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              child:               Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _statItem('💡', l10n.profileLevelSummary(litCount)),
                  _statItem('🍅', l10n.profilePomodoroSummary(pomoCount)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileCard(
    BuildContext context,
    AppLocalizations l10n,
    profile,
    int litCount,
    int pomoCount,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundImage:
                  profile.avatarPath != null && File(profile.avatarPath!).existsSync()
                      ? FileImage(File(profile.avatarPath!))
                      : null,
              child: profile.avatarPath == null
                  ? const Icon(Icons.person, size: 40)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.nickname,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (profile.bio.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      profile.bio,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.outline,
                          ),
                    ),
                  ],
                  if (profile.longTermGoal.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primaryContainer
                            .withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '🎯 ${profile.longTermGoal}',
                        style: const TextStyle(fontSize: 12),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProfileEditPage()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String icon, String text) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  void _openAiAnalysis(AppLocalizations l10n) {
    if (!AIService.instance.hasApiKey) {
      showSnack(context, '${l10n.profileAiNeedKey}（${l10n.settings} → AI 配置）');
      return;
    }
    if (SkillRepository.instance.countLitNodes(leafOnly: false) == 0) {
      showSnack(context, l10n.profileAiNeedLit);
      return;
    }
    showDialog(
      context: context,
      builder: (_) => const AiAnalysisDialog(),
    );
  }

  void _showDetails(AppLocalizations l10n, List<String> dims, List<double> vals) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.profileViewDetails,
                style: Theme.of(ctx).textTheme.titleMedium),
            const SizedBox(height: 16),
            for (var i = 0; i < dims.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(dims[i],
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: vals[i] / 100,
                          minHeight: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 36,
                      child: Text(
                        '${vals[i].round()}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
