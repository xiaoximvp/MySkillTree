import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../data/models/achievement.dart';
import '../../data/repositories/achievement_repository.dart';
import '../../data/services/share_service.dart';

/// 全屏成就解锁动画（Overlay）
/// 彩带/徽章/粒子效果的简化实现：缩放旋转 + 光晕 + 粒子
class UnlockAnimationOverlay extends StatefulWidget {
  final Achievement achievement;
  final VoidCallback? onDone;

  const UnlockAnimationOverlay({
    super.key,
    required this.achievement,
    this.onDone,
  });

  /// 展示解锁动画（叠加在 root overlay 上）
  static void show(
    BuildContext context,
    Achievement achievement,
  ) {
    final overlay = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => UnlockAnimationOverlay(
        achievement: achievement,
        onDone: () => entry.remove(),
      ),
    );
    overlay.insert(entry);
  }

  @override
  State<UnlockAnimationOverlay> createState() => _UnlockAnimationOverlayState();
}

class _UnlockAnimationOverlayState extends State<UnlockAnimationOverlay> {
  bool _showShare = false;
  final _shareKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // 动画结束后显示分享按钮
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _showShare = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ach = widget.achievement;
    final repo = AchievementRepository.instance;

    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.82),
        child: RepaintBoundary(
          key: _shareKey,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 徽章
                Text(
                  ach.icon,
                  style: const TextStyle(fontSize: 110),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0, 0),
                      end: const Offset(1, 1),
                      duration: 700.ms,
                      curve: Curves.elasticOut,
                    )
                    .rotate(begin: -0.4, end: 0, duration: 700.ms)
                    .then()
                    .shimmer(duration: 900.ms, color: Colors.amber),
                const SizedBox(height: 24),
                Text(
                  '${l10n.achCongrats}!',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ).animate().fadeIn(delay: 400.ms),
                const SizedBox(height: 8),
                Text(
                  repo.displayName(ach, (k) => _localize(l10n, k)),
                  style: const TextStyle(
                    color: Colors.amber,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ).animate().fadeIn(delay: 600.ms).scaleY(begin: 0.5),
                const SizedBox(height: 8),
                Text(
                  repo.displayDesc(ach, (k) => _localize(l10n, k)),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ).animate().fadeIn(delay: 800.ms),
                const SizedBox(height: 40),
                if (_showShare)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: _share,
                        icon: const Icon(Icons.share),
                        label: Text(l10n.achShare),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => widget.onDone?.call(),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        child: Text(l10n.close),
                      ),
                    ],
                  ).animate().fadeIn(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _localize(AppLocalizations l10n, String key) {
    switch (key) {
      case 'achievement_lit_master_0_title':
        return l10n.achievementLitMaster0Title;
      case 'achievement_lit_master_1_title':
        return l10n.achievementLitMaster1Title;
      case 'achievement_lit_master_2_title':
        return l10n.achievementLitMaster2Title;
      case 'achievement_lit_master_3_title':
        return l10n.achievementLitMaster3Title;
      case 'achievement_focus_master_0_title':
        return l10n.achievementFocusMaster0Title;
      case 'achievement_focus_master_1_title':
        return l10n.achievementFocusMaster1Title;
      case 'achievement_focus_master_2_title':
        return l10n.achievementFocusMaster2Title;
      case 'achievement_focus_master_3_title':
        return l10n.achievementFocusMaster3Title;
      case 'achievement_persistence_0_title':
        return l10n.achievementPersistence0Title;
      case 'achievement_persistence_1_title':
        return l10n.achievementPersistence1Title;
      case 'achievement_persistence_2_title':
        return l10n.achievementPersistence2Title;
      case 'achievement_chain_master_0_title':
        return l10n.achievementChainMaster0Title;
      case 'achievement_lit_master_0_desc':
        return l10n.achievementLitMaster0Desc;
      case 'achievement_lit_master_1_desc':
        return l10n.achievementLitMaster1Desc;
      case 'achievement_lit_master_2_desc':
        return l10n.achievementLitMaster2Desc;
      case 'achievement_lit_master_3_desc':
        return l10n.achievementLitMaster3Desc;
      case 'achievement_focus_master_0_desc':
        return l10n.achievementFocusMaster0Desc;
      case 'achievement_focus_master_1_desc':
        return l10n.achievementFocusMaster1Desc;
      case 'achievement_focus_master_2_desc':
        return l10n.achievementFocusMaster2Desc;
      case 'achievement_focus_master_3_desc':
        return l10n.achievementFocusMaster3Desc;
      case 'achievement_persistence_0_desc':
        return l10n.achievementPersistence0Desc;
      case 'achievement_persistence_1_desc':
        return l10n.achievementPersistence1Desc;
      case 'achievement_persistence_2_desc':
        return l10n.achievementPersistence2Desc;
      case 'achievement_chain_master_0_desc':
        return l10n.achievementChainMaster0Desc;
      default:
        return key;
    }
  }

  Future<void> _share() async {
    final boundary = _shareKey.currentContext?.findRenderObject()
        as RenderRepaintBoundary?;
    if (boundary == null) return;
    final bytes = await ShareService.instance.captureBoundary(boundary);
    if (bytes == null) return;
    await ShareService.instance.shareImage(bytes);
  }
}
