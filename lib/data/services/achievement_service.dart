import '../models/achievement.dart';
import '../models/skill_node.dart';
import '../repositories/achievement_repository.dart';
import '../repositories/daily_log_repository.dart';
import '../repositories/pomodoro_repository.dart';
import '../repositories/skill_repository.dart';

/// 成就判定服务：基于当前数据评估所有成就进度
class AchievementService {
  AchievementService._();
  static final AchievementService instance = AchievementService._();

  final _achievementRepo = AchievementRepository.instance;
  final _skillRepo = SkillRepository.instance;
  final _pomoRepo = PomodoroRepository.instance;
  final _dailyLog = DailyLogRepository.instance;

  /// 评估所有内置成就，返回本次新解锁的成就列表
  List<Achievement> evaluateAll() {
    final newly = <Achievement>[];
    if (!_achievementRepo.isAvailable) return newly;

    final litCount = _skillRepo.countLitNodes(leafOnly: false);
    final completedPomos = _pomoRepo.countCompleted();
    final streak = _calcStreak();
    final chainCount = _countLitChains();

    for (final ach in _achievementRepo.getAll()) {
      if (ach.isUnlocked) continue;
      final current = _currentFor(
        ach,
        litCount,
        completedPomos,
        streak,
        chainCount,
      );
      final unlocked = _achievementRepo.updateProgress(
        ach.achievementId,
        current,
        target: ach.target,
      );
      newly.addAll(unlocked);
    }

    // 记录解锁日志并返回
    if (newly.isNotEmpty) {
      final date = DateTime.now();
      for (var i = 0; i < newly.length; i++) {
        _dailyLog.recordAchievementUnlocked(date);
      }
    }
    return newly;
  }

  int _currentFor(
    Achievement ach,
    int litCount,
    int completedPomos,
    int streak,
    int chainCount,
  ) {
    switch (ach.type) {
      case 'lit_master':
        return litCount;
      case 'focus_master':
        return completedPomos;
      case 'persistence':
        return streak;
      case 'chain_master':
        return chainCount;
      default:
        return ach.currentValue;
    }
  }

  /// 连续学习天数（有记录即算，允许今天未记录）
  int _calcStreak() {
    var streak = 0;
    var day = DateTime.now();
    if ((_dailyLog.getByDate(day)?.totalFocusMinutes ?? 0) == 0) {
      day = day.subtract(const Duration(days: 1));
    }
    while ((_dailyLog.getByDate(day)?.totalFocusMinutes ?? 0) > 0) {
      streak++;
      day = day.subtract(const Duration(days: 1));
      if (streak > 3650) break;
    }
    return streak;
  }

  /// 完整点亮的依赖链数量（根 → 叶子，链上所有节点已点亮）
  int _countLitChains() {
    final all = _skillRepo.getPersonalTreeNodes();
    if (all.isEmpty) return 0;
    final nodeMap = {for (final n in all) n.nodeId: n};
    final children = <String?, List<SkillNode>>{};
    for (final n in all) {
      children.putIfAbsent(n.parentId, () => []).add(n);
    }

    var chains = 0;
    // DFS：统计每个根 → 叶子的路径是否全部点亮
    void dfs(String nodeId, List<String> path) {
      final node = nodeMap[nodeId];
      if (node == null) return;
      path.add(nodeId);
      final kids = children[nodeId] ?? const <SkillNode>[];
      if (kids.isEmpty) {
        // 叶子：检查整条路径是否全点亮
        final allLit = path.every((id) {
          final n = nodeMap[id];
          return n != null && n.isLit;
        });
        if (allLit) chains++;
      } else {
        for (final k in kids) {
          dfs(k.nodeId, List.of(path));
        }
      }
    }

    for (final root in children[null] ?? const <SkillNode>[]) {
      dfs(root.nodeId, []);
    }
    return chains;
  }
}
