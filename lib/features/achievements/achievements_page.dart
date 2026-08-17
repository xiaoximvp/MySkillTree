import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/achievement.dart';
import '../../data/repositories/achievement_repository.dart';
import '../../data/services/achievement_service.dart';
import '../../widgets/common/common_widgets.dart';
import 'unlock_animation_overlay.dart';

/// 成就墙页面
class AchievementsPage extends ConsumerStatefulWidget {
  const AchievementsPage({super.key});

  @override
  ConsumerState<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends ConsumerState<AchievementsPage> {
  final _repo = AchievementRepository.instance;

  @override
  Widget build(BuildContext context) {
    ref.watch(achievementVersionProvider);
    final l10n = AppLocalizations.of(context);
    final achievements = _repo.getAllSorted();
    final unlocked = achievements.where((a) => a.isUnlocked).length;

    return Scaffold(
      appBar: AppBar(
        title: Text('🏆 ${l10n.achTitle}'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'custom_ach',
        tooltip: l10n.achCreateCustom,
        onPressed: () => _createCustom(l10n),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // 进度头部
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Text(
                  '🎉 ${l10n.achUnlockedAll} $unlocked/${achievements.length}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                _progressBar(unlocked, achievements.length),
              ],
            ),
          ),
          Expanded(
            child: achievements.isEmpty
                ? const EmptyState(message: '暂无成就', icon: Icons.emoji_events)
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),
                    itemCount: achievements.length,
                    itemBuilder: (context, index) {
                      return _AchCard(
                        achievement: achievements[index],
                        onTap: () => _showDetail(context, achievements[index]),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _progressBar(int current, int total) {
    return SizedBox(
      width: 120,
      child: LinearProgressIndicator(
        value: total == 0 ? 0 : current / total,
        borderRadius: BorderRadius.circular(4),
        minHeight: 8,
      ),
    );
  }

  void _showDetail(BuildContext context, Achievement ach) {
    final l10n = AppLocalizations.of(context);
    final achRepo = _repo;
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(ach.icon, style: const TextStyle(fontSize: 56)),
            const SizedBox(height: 12),
            Text(
              achRepo.displayName(ach, (k) => _localize(l10n, k)),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              achRepo.displayDesc(ach, (k) => _localize(l10n, k)),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (ach.isUnlocked)
              Text(
                '${l10n.achUnlockAt} ${ach.unlockedAt != null ? _formatTs(ach.unlockedAt!) : ''}',
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.outline,
                ),
              )
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: ach.progress,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${l10n.achProgress}: ${ach.currentValue}/${ach.target}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            if (ach.type == 'custom' && !ach.isUnlocked)
              FilledButton(
                onPressed: () {
                  _repo.unlockCustom(ach.achievementId);
                  ref.read(achievementVersionProvider.notifier).state++;
                  Navigator.pop(ctx);
                },
                child: Text(l10n.achAchieved),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _createCustom(AppLocalizations l10n) async {
    final nameCtrl = TextEditingController();
    final iconCtrl = TextEditingController(text: '🎯');
    final descCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.achCreateCustom),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: l10n.achCustomName,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: iconCtrl,
              decoration: InputDecoration(
                labelText: l10n.achCustomIcon,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              decoration: InputDecoration(
                labelText: l10n.achCustomDesc,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (ok == true) {
      _repo.createCustom(
        name: nameCtrl.text.trim().isEmpty ? '🎯' : nameCtrl.text.trim(),
        icon: iconCtrl.text.trim().isEmpty ? '🎯' : iconCtrl.text.trim(),
        desc: descCtrl.text.trim(),
      );
      ref.read(achievementVersionProvider.notifier).state++;
    }
  }

  String _formatTs(int ts) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  String _localize(AppLocalizations l10n, String key) {
    return _AchCard.localize(l10n, key);
  }
}

/// 成就卡片
class _AchCard extends StatelessWidget {
  final Achievement achievement;
  final VoidCallback onTap;

  const _AchCard({required this.achievement, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ach = achievement;
    final unlocked = ach.isUnlocked;

    return Card(
      color: unlocked
          ? AppPalette.primary.withValues(alpha: 0.12)
          : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 图标：未解锁为灰色剪影
              Text(
                unlocked ? ach.icon : '❔',
                style: TextStyle(
                  fontSize: 34,
                  color: unlocked ? null : Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _title(l10n, ach),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: unlocked ? null : Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 6),
              if (!unlocked)
                Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: ach.progress,
                        minHeight: 4,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${ach.currentValue}/${ach.target}',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                )
              else
                Icon(
                  Icons.verified,
                  size: 16,
                  color: AppPalette.secondary,
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _title(AppLocalizations l10n, Achievement ach) {
    return AchievementRepository.instance.displayName(
      ach,
      (k) => localize(l10n, k),
    );
  }

  static String localize(AppLocalizations l10n, String key) {
    final map = {
      'achievement_lit_master_0_title': l10n.achievementLitMaster0Title,
      'achievement_lit_master_1_title': l10n.achievementLitMaster1Title,
      'achievement_lit_master_2_title': l10n.achievementLitMaster2Title,
      'achievement_lit_master_3_title': l10n.achievementLitMaster3Title,
      'achievement_focus_master_0_title': l10n.achievementFocusMaster0Title,
      'achievement_focus_master_1_title': l10n.achievementFocusMaster1Title,
      'achievement_focus_master_2_title': l10n.achievementFocusMaster2Title,
      'achievement_focus_master_3_title': l10n.achievementFocusMaster3Title,
      'achievement_persistence_0_title': l10n.achievementPersistence0Title,
      'achievement_persistence_1_title': l10n.achievementPersistence1Title,
      'achievement_persistence_2_title': l10n.achievementPersistence2Title,
      'achievement_chain_master_0_title': l10n.achievementChainMaster0Title,
      'achievement_lit_master_0_desc': l10n.achievementLitMaster0Desc,
      'achievement_lit_master_1_desc': l10n.achievementLitMaster1Desc,
      'achievement_lit_master_2_desc': l10n.achievementLitMaster2Desc,
      'achievement_lit_master_3_desc': l10n.achievementLitMaster3Desc,
      'achievement_focus_master_0_desc': l10n.achievementFocusMaster0Desc,
      'achievement_focus_master_1_desc': l10n.achievementFocusMaster1Desc,
      'achievement_focus_master_2_desc': l10n.achievementFocusMaster2Desc,
      'achievement_focus_master_3_desc': l10n.achievementFocusMaster3Desc,
      'achievement_persistence_0_desc': l10n.achievementPersistence0Desc,
      'achievement_persistence_1_desc': l10n.achievementPersistence1Desc,
      'achievement_persistence_2_desc': l10n.achievementPersistence2Desc,
      'achievement_chain_master_0_desc': l10n.achievementChainMaster0Desc,
    };
    return map[key] ?? key;
  }
}

/// 外部入口：数据变化后评估成就并播放解锁动画
void evaluateAndShowAchievements(
  BuildContext context, {
  required WidgetRef ref,
}) {
  final newly = AchievementService.instance.evaluateAll();
  if (newly.isNotEmpty) {
    ref.read(achievementVersionProvider.notifier).state++;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final ach in newly) {
        UnlockAnimationOverlay.show(context, ach);
      }
    });
  }
}
