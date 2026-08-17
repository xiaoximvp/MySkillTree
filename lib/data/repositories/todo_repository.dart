import 'package:objectbox/objectbox.dart';

import '../../objectbox.g.dart' show TodoItem_;
import '../models/todo_item.dart';
import '../objectbox/objectbox_service.dart';

/// 待办仓库
class TodoRepository {
  TodoRepository._();
  static final TodoRepository instance = TodoRepository._();

  Box<TodoItem> get _box => ObjectBoxService.instance.todoBox!;

  bool get isAvailable => ObjectBoxService.instance.todoBox != null;

  /// 列出所有待办（未完成在前，按目标日期/创建时间排序）
  List<TodoItem> list() {
    final all = _box.getAll();
    all.sort((a, b) {
      if (a.done != b.done) return a.done ? 1 : -1; // 未完成在前
      final at = a.targetDate ?? (a.createdAt + 0x7fffffffffffffff ~/ 2);
      final bt = b.targetDate ?? (b.createdAt + 0x7fffffffffffffff ~/ 2);
      return at.compareTo(bt);
    });
    return all;
  }

  TodoItem add(String name, {String content = '', int? targetDate}) {
    final item = TodoItem(
      name: name,
      content: content,
      targetDate: targetDate,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    _box.put(item);
    return item;
  }

  TodoItem update(
    int id, {
    String? name,
    String? content,
    int? targetDate,
  }) {
    final item = _box.get(id)!;
    item.name = name ?? item.name;
    item.content = content ?? item.content;
    item.targetDate = targetDate ?? item.targetDate;
    _box.put(item);
    return item;
  }

  void toggleDone(int id) {
    final item = _box.get(id);
    if (item == null) return;
    item.done = !item.done;
    _box.put(item);
  }

  void delete(int id) {
    _box.remove(id);
  }
}
