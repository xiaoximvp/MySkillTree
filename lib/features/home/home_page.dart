import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../data/services/achievement_service.dart';
import '../achievements/achievements_page.dart';
import '../achievements/unlock_animation_overlay.dart';
import '../dashboard/dashboard_page.dart';
import '../pomodoro/pomodoro_page.dart';
import '../profile/profile_page.dart';
import '../skill_tree/skill_tree_page.dart';
import '../todo/todo_page.dart';

/// 主页面：底部 5 Tab 导航 + 全局成就监听
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    // 监听数据变化 → 评估成就 → 播放解锁动画
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _setupAchievementListener();
    });
  }

  void _setupAchievementListener() {
    ref.listen(skillVersionProvider, (prev, next) => _evaluateAchievements());
    ref.listen(pomodoroVersionProvider, (prev, next) => _evaluateAchievements());
    ref.listen(dailyLogVersionProvider, (prev, next) => _evaluateAchievements());
  }

  void _evaluateAchievements() {
    if (!mounted) return;
    final newly = AchievementService.instance.evaluateAll();
    if (newly.isNotEmpty) {
      ref.read(achievementVersionProvider.notifier).state++;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        for (final ach in newly) {
          UnlockAnimationOverlay.show(context, ach);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = [
      const SkillTreePage(),
      const PomodoroPage(),
      const TodoPage(),
      const DashboardPage(),
      const AchievementsPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.account_tree_outlined),
            selectedIcon: const Icon(Icons.account_tree),
            label: l10n.tabSkillTree,
          ),
          NavigationDestination(
            icon: const Icon(Icons.timer_outlined),
            selectedIcon: const Icon(Icons.timer),
            label: l10n.tabFocus,
          ),
          NavigationDestination(
            icon: const Icon(Icons.checklist_outlined),
            selectedIcon: const Icon(Icons.checklist),
            label: l10n.tabTodo,
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            selectedIcon: const Icon(Icons.insights),
            label: l10n.tabDashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.emoji_events_outlined),
            selectedIcon: const Icon(Icons.emoji_events),
            label: l10n.tabAchievements,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person),
            label: l10n.tabProfile,
          ),
        ],
      ),
    );
  }
}
