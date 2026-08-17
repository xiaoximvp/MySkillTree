import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../data/models/todo_item.dart';
import '../../data/repositories/todo_repository.dart';
import '../../widgets/common/common_widgets.dart';

/// 待办页：一个待办一行，支持完成打钩、目标时间、剩余天数
class TodoPage extends ConsumerStatefulWidget {
  const TodoPage({super.key});

  @override
  ConsumerState<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends ConsumerState<TodoPage> {
  final _repo = TodoRepository.instance;

  @override
  Widget build(BuildContext context) {
    ref.watch(todoVersionProvider);
    final l10n = AppLocalizations.of(context);
    final items = _repo.list();

    return Scaffold(
      appBar: AppBar(
        title: Text('✅ ${l10n.tabTodo}'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _editTodo(l10n),
        child: const Icon(Icons.add),
      ),
      body: items.isEmpty
          ? EmptyState(
              message: l10n.todoEmpty,
              icon: Icons.checklist_outlined,
            )
          : ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final todo = items[index];
                return _buildTodoTile(l10n, todo);
              },
            ),
    );
  }

  Widget _buildTodoTile(AppLocalizations l10n, TodoItem todo) {
    final scheme = Theme.of(context).colorScheme;
    final days = todo.daysRemaining();
    final overdue = days != null && days < 0;

    return ListTile(
      leading: Checkbox(
        value: todo.done,
        onChanged: (_) {
          _repo.toggleDone(todo.id);
          ref.read(todoVersionProvider.notifier).state++;
        },
      ),
      title: Text(
        todo.name,
        style: TextStyle(
          decoration: todo.done ? TextDecoration.lineThrough : null,
          color: todo.done ? scheme.outline : null,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (todo.content.isNotEmpty)
            Text(
              todo.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                color: todo.done ? scheme.outline : scheme.onSurfaceVariant,
              ),
            ),
          if (days != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                overdue ? '⚠️ ${l10n.todoOverdue} ${-days}${l10n.todoDays}' : '⏳ ${l10n.todoRemain} $days${l10n.todoDays}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: overdue ? scheme.error : scheme.primary,
                ),
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            onPressed: () => _editTodo(l10n, todo: todo),
          ),
          IconButton(
            icon: Icon(Icons.delete_outline, size: 18, color: scheme.error),
            onPressed: () async {
              final ok = await showConfirmDialog(
                context,
                title: l10n.delete,
                message: '${l10n.todoDeleteConfirm}「${todo.name}」？',
                confirmText: l10n.delete,
              );
              if (!ok) return;
              _repo.delete(todo.id);
              ref.read(todoVersionProvider.notifier).state++;
            },
          ),
        ],
      ),
      onTap: () => _editTodo(l10n, todo: todo),
    );
  }

  Future<void> _editTodo(AppLocalizations l10n, {TodoItem? todo}) async {
    final nameCtrl = TextEditingController(text: todo?.name ?? '');
    final contentCtrl = TextEditingController(text: todo?.content ?? '');
    DateTime? target = todo?.targetDate != null
        ? DateTime.fromMillisecondsSinceEpoch(todo!.targetDate!)
        : null;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          title: Text(todo == null ? l10n.todoAdd : l10n.todoEdit),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  decoration: InputDecoration(
                    labelText: l10n.todoName,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: contentCtrl,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: l10n.todoContent,
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_outlined),
                  title: Text(
                    target == null
                        ? l10n.todoSetDate
                        : '${target!.year}-${target!.month.toString().padLeft(2, '0')}-${target!.day.toString().padLeft(2, '0')}',
                  ),
                  trailing: target != null
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () =>
                              setDlgState(() => target = null),
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: target ?? DateTime.now(),
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setDlgState(() => target = picked);
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                Navigator.pop(ctx, {
                  'name': name,
                  'content': contentCtrl.text.trim(),
                  'target': target?.millisecondsSinceEpoch,
                });
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
    if (result == null) return;

    if (todo == null) {
      _repo.add(
        result['name'] as String,
        content: result['content'] as String? ?? '',
        targetDate: result['target'] as int?,
      );
    } else {
      _repo.update(
        todo.id,
        name: result['name'] as String,
        content: result['content'] as String? ?? '',
        targetDate: result['target'] as int?,
      );
    }
    ref.read(todoVersionProvider.notifier).state++;
  }
}
