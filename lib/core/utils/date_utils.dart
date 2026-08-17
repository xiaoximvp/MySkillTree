/// 日期工具
library;

/// 生成日期键 yyyymmdd
int dateKeyOf(DateTime dt) {
  return dt.year * 10000 + dt.month * 100 + dt.day;
}

/// 从日期键解析日期
DateTime dateFromKey(int key) {
  final year = key ~/ 10000;
  final month = (key % 10000) ~/ 100;
  final day = key % 100;
  return DateTime(year, month, day);
}

/// 格式化时间为 HH:mm
String formatTimeHM(DateTime dt) {
  final h = dt.hour.toString().padLeft(2, '0');
  final m = dt.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

/// 判断两个日期是否同一天
bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// 当月第一天
DateTime monthStart(DateTime dt) => DateTime(dt.year, dt.month, 1);

/// 下月第一天
DateTime nextMonthStart(DateTime dt) => DateTime(dt.year, dt.month + 1, 1);

/// 月份天数
int daysInMonth(DateTime dt) {
  return DateTime(dt.year, dt.month + 1, 0).day;
}

/// 所在周的星期一（一周从周一开始）
DateTime weekStart(DateTime dt) {
  final wd = dt.weekday - 1; // Monday=0
  return DateTime(dt.year, dt.month, dt.day - wd);
}

/// 返回 [start, end) 区间内所有日期
List<DateTime> rangeDays(DateTime start, DateTime end) {
  final result = <DateTime>[];
  var cur = DateTime(start.year, start.month, start.day);
  while (cur.isBefore(end)) {
    result.add(cur);
    cur = cur.add(const Duration(days: 1));
  }
  return result;
}

/// 格式化时长：分钟 -> "1h30m" / "45m"
String formatMinutes(int minutes) {
  if (minutes < 60) return '${minutes}m';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0 ? '${h}h' : '${h}h${m}m';
}
