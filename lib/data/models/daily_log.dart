import 'dart:convert';

import 'package:objectbox/objectbox.dart';

/// 每日学习日志（热力图数据来源 + 变更记录）
@Entity()
class DailyLog {
  @Id()
  int id = 0;

  /// 日期键 yyyymmdd（唯一）
  @Unique()
  int dateKey = 0;

  /// 当日完成番茄钟数
  int pomodoroCount = 0;

  /// 当日学习总时长（分钟）
  int totalFocusMinutes = 0;

  /// 当日净点亮数（点亮 - 删除）
  int litCount = 0;

  /// 当日技能变更列表 JSON 数组
  /// 元素：{time, nodeId, name, action: lit/upgrade/delete/create, level}
  String skillChanges = '[]';

  /// 当日解锁成就数
  int unlockedAchievements = 0;

  int updatedAt = 0;

  DailyLog({
    this.dateKey = 0,
    this.pomodoroCount = 0,
    this.totalFocusMinutes = 0,
    this.litCount = 0,
    this.skillChanges = '[]',
    this.unlockedAchievements = 0,
    this.updatedAt = 0,
  });

  /// 解析变更列表
  List<Map<String, dynamic>> get changesList {
    try {
      final raw = jsonDecode(skillChanges);
      if (raw is List) {
        return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      }
    } catch (_) {}
    return [];
  }

  /// 追加一条变更记录
  void addChange(Map<String, dynamic> change) {
    final list = changesList;
    list.insert(0, change); // 倒序插入，最新在前
    skillChanges = jsonEncode(list);
    updatedAt = DateTime.now().millisecondsSinceEpoch;
  }
}
