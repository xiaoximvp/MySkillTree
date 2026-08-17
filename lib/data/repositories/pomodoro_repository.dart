import 'package:objectbox/objectbox.dart';

import '../../core/utils/date_utils.dart';
import '../../objectbox.g.dart' show PomodoroRecord_;
import '../models/pomodoro_record.dart';
import '../objectbox/objectbox_service.dart';

/// 番茄钟记录仓库
class PomodoroRepository {
  PomodoroRepository._();
  static final PomodoroRepository instance = PomodoroRepository._();

  Box<PomodoroRecord> get _box => ObjectBoxService.instance.pomodoroBox!;

  bool get isAvailable => ObjectBoxService.instance.pomodoroBox != null;

  /// 新增记录
  PomodoroRecord add({
    required String skillNodeId,
    required String skillName,
    required int focusMinutes,
    required int breakMinutes,
    required DateTime startTime,
    required DateTime endTime,
    required bool isCompleted,
    String? note,
  }) {
    final record = PomodoroRecord(
      skillNodeId: skillNodeId,
      skillName: skillName,
      focusMinutes: focusMinutes,
      breakMinutes: breakMinutes,
      startTime: startTime.millisecondsSinceEpoch,
      endTime: endTime.millisecondsSinceEpoch,
      isCompleted: isCompleted,
      dateKey: dateKeyOf(endTime), // 跨零点按完成时间归属
      note: note,
    );
    _box.put(record);
    return record;
  }

  /// 按日期区间查询（[startDate, endDate] 含两端）
  List<PomodoroRecord> queryRange(DateTime startDate, DateTime endDate) {
    final start = dateKeyOf(startDate);
    final end = dateKeyOf(endDate);
    final cond = PomodoroRecord_.dateKey.greaterOrEqual(start) &
        PomodoroRecord_.dateKey.lessOrEqual(end);
    final q = _box
        .query(cond)
        .order(PomodoroRecord_.dateKey, flags: Order.descending)
        .build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 某一天的全部记录
  List<PomodoroRecord> queryByDate(DateTime date) {
    final key = dateKeyOf(date);
    final q = _box
        .query(PomodoroRecord_.dateKey.equals(key))
        .order(PomodoroRecord_.endTime)
        .build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 某一天完成（含放弃）的番茄钟数
  int countByDate(DateTime date) {
    return _box
        .query(PomodoroRecord_.dateKey.equals(dateKeyOf(date)))
        .build()
        .count();
  }

  /// 某一天完成的专注总时长（分钟）
  int focusMinutesByDate(DateTime date) {
    final records = queryByDate(date);
    var total = 0;
    for (final r in records) {
      if (r.isCompleted) total += r.focusMinutes;
    }
    return total;
  }

  /// 累计完成的番茄钟总数
  int countCompleted() {
    return _box
        .query(PomodoroRecord_.isCompleted.equals(true))
        .build()
        .count();
  }

  /// 全部记录（导出用）
  List<PomodoroRecord> getAll() => _box.getAll();
}
