import 'package:objectbox/objectbox.dart';

/// 待办事项
@Entity()
class TodoItem {
  @Id()
  int id = 0;

  /// 待办名
  String name;

  /// 待办对应内容
  String content = '';

  /// 是否完成
  bool done = false;

  /// 目标时间点（epoch ms，可空）
  int? targetDate;

  int createdAt = 0;

  TodoItem({
    required this.name,
    this.content = '',
    this.done = false,
    this.targetDate,
    this.createdAt = 0,
  });

  /// 距目标日期还剩多少天（负数=已过期，null=无目标）
  int? daysRemaining({DateTime? now}) {
    final t = targetDate;
    if (t == null) return null;
    final n = now ?? DateTime.now();
    final target = DateTime.fromMillisecondsSinceEpoch(t);
    final today = DateTime(n.year, n.month, n.day);
    final targetDay = DateTime(target.year, target.month, target.day);
    return targetDay.difference(today).inDays;
  }
}
