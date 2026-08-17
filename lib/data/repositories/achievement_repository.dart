import 'dart:convert';

import 'package:objectbox/objectbox.dart';

import '../../core/constants/app_constants.dart';
import '../../objectbox.g.dart' show Achievement_;
import '../models/achievement.dart';
import '../objectbox/objectbox_service.dart';

/// 成就仓库
class AchievementRepository {
  AchievementRepository._();
  static final AchievementRepository instance = AchievementRepository._();

  Box<Achievement> get _box => ObjectBoxService.instance.achievementBox!;

  bool get isAvailable => ObjectBoxService.instance.achievementBox != null;

  /// 首次启动时注入内置成就种子（幂等）
  int seedIfNeeded() {
    if (!isAvailable) return 0;
    if (_box.count() > 0) return 0;
    final achievements = AchievementSeeds.all
        .map((e) => Achievement(
              achievementId: e['achievementId'] as String,
              type: e['type'] as String,
              titleKey: e['titleKey'] as String,
              descKey: e['descKey'] as String,
              icon: e['icon'] as String,
              target: e['target'] as int,
            ))
        .toList();
    _box.putMany(achievements);
    return achievements.length;
  }

  /// 全部成就
  List<Achievement> getAll() {
    final q = _box.query().order(Achievement_.id).build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 全部成就（按解锁状态排序：已解锁在前）
  List<Achievement> getAllSorted() {
    final list = getAll();
    list.sort((a, b) {
      if (a.isUnlocked != b.isUnlocked) return a.isUnlocked ? -1 : 1;
      return a.id.compareTo(b.id);
    });
    return list;
  }

  /// 按类型查询
  List<Achievement> getByType(String type) {
    final q = _box.query(Achievement_.type.equals(type)).build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 更新进度并判断解锁
  /// 返回本次新解锁的成就列表
  List<Achievement> updateProgress(
    String achievementId,
    int currentValue, {
    required int target,
  }) {
    final ach = _box
        .query(Achievement_.achievementId.equals(achievementId))
        .build()
        .findFirst();
    if (ach == null) return [];
    ach.currentValue = currentValue;
    ach.target = target;
    ach.progress = target <= 0 ? 0.0 : (currentValue / target).clamp(0.0, 1.0);
    final newly = <Achievement>[];
    if (!ach.isUnlocked && ach.progress >= 1.0) {
      ach.isUnlocked = true;
      ach.unlockedAt = DateTime.now().millisecondsSinceEpoch;
      newly.add(ach);
    }
    _box.put(ach);
    return newly;
  }

  /// 直接更新单个成就对象
  void put(Achievement ach) => _box.put(ach);

  /// 自定义成就
  Achievement createCustom({
    required String name,
    required String icon,
    required String desc,
  }) {
    final ach = Achievement(
      achievementId: 'custom-${DateTime.now().millisecondsSinceEpoch}',
      type: 'custom',
      titleKey: '', // 自定义成就直接存名称
      descKey: '',
      icon: icon,
      target: 1,
      configJson: jsonEncode({'name': name, 'desc': desc}),
    );
    _box.put(ach);
    return ach;
  }

  /// 手动点亮自定义成就
  void unlockCustom(String achievementId) {
    final ach = _box
        .query(Achievement_.achievementId.equals(achievementId))
        .build()
        .findFirst();
    if (ach == null || ach.isUnlocked) return;
    ach.isUnlocked = true;
    ach.unlockedAt = DateTime.now().millisecondsSinceEpoch;
    ach.progress = 1.0;
    _box.put(ach);
  }

  /// 自定义成就显示名（无 i18n key 时读取 configJson）
  String displayName(Achievement ach, String Function(String key) localize) {
    if (ach.titleKey.isNotEmpty) return localize(ach.titleKey);
    final cfg = ach.configJson;
    if (cfg != null) {
      try {
        final map = jsonDecode(cfg);
        return (map['name'] as String?) ?? ach.achievementId;
      } catch (_) {}
    }
    return ach.achievementId;
  }

  /// 自定义成就描述
  String displayDesc(Achievement ach, String Function(String key) localize) {
    if (ach.descKey.isNotEmpty) return localize(ach.descKey);
    final cfg = ach.configJson;
    if (cfg != null) {
      try {
        final map = jsonDecode(cfg);
        return (map['desc'] as String?) ?? '';
      } catch (_) {}
    }
    return '';
  }

  int countUnlocked() {
    return _box
        .query(Achievement_.isUnlocked.equals(true))
        .build()
        .count();
  }
}
