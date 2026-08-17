import 'package:objectbox/objectbox.dart';

import '../../core/utils/date_utils.dart';
import '../../objectbox.g.dart' show DailyLog_;
import '../models/daily_log.dart';
import '../objectbox/objectbox_service.dart';

/// 每日日志仓库（热力图数据源 + 技能变更记录）
class DailyLogRepository {
  DailyLogRepository._();
  static final DailyLogRepository instance = DailyLogRepository._();

  Box<DailyLog> get _box => ObjectBoxService.instance.dailyLogBox!;

  bool get isAvailable => ObjectBoxService.instance.dailyLogBox != null;

  /// 获取某日日志（不存在返回 null）
  DailyLog? getByDate(DateTime date) {
    final key = dateKeyOf(date);
    final q = _box.query(DailyLog_.dateKey.equals(key)).build();
    final r = q.findFirst();
    q.close();
    return r;
  }

  /// 获取某日日志，不存在则创建
  DailyLog getOrCreate(DateTime date) {
    return getByDate(date) ?? DailyLog(dateKey: dateKeyOf(date));
  }

  /// 追加一条技能变更记录
  void addChange(DateTime date, Map<String, dynamic> change) {
    final log = getOrCreate(date);
    log.addChange(change);
    _box.put(log);
  }

  /// 记录番茄钟完成：累加时长与次数
  void recordPomodoro(DateTime date, int focusMinutes) {
    final log = getOrCreate(date);
    log.pomodoroCount++;
    log.totalFocusMinutes += focusMinutes;
    log.updatedAt = DateTime.now().millisecondsSinceEpoch;
    _box.put(log);
  }

  /// 记录点亮数（可为负，表示删除）
  void recordLit(DateTime date, int delta) {
    final log = getOrCreate(date);
    log.litCount += delta;
    log.updatedAt = DateTime.now().millisecondsSinceEpoch;
    _box.put(log);
  }

  /// 记录解锁成就
  void recordAchievementUnlocked(DateTime date) {
    final log = getOrCreate(date);
    log.unlockedAchievements++;
    log.updatedAt = DateTime.now().millisecondsSinceEpoch;
    _box.put(log);
  }

  /// 区间查询（含两端）
  List<DailyLog> queryRange(DateTime startDate, DateTime endDate) {
    final start = dateKeyOf(startDate);
    final end = dateKeyOf(endDate);
    final cond = DailyLog_.dateKey.greaterOrEqual(start) &
        DailyLog_.dateKey.lessOrEqual(end);
    final q = _box.query(cond).build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 生成 dateKey -> DailyLog 映射（热力图用）
  Map<int, DailyLog> rangeMap(DateTime startDate, DateTime endDate) {
    return {for (final l in queryRange(startDate, endDate)) l.dateKey: l};
  }

  /// 有学习记录的总天数
  int countActiveDays() {
    return _box
        .query(DailyLog_.totalFocusMinutes.greaterThan(0))
        .build()
        .count();
  }

  /// 全部日志（导出用）
  List<DailyLog> getAll() => _box.getAll();
}
