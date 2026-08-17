import 'package:flutter/material.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/daily_log.dart';

/// 当日技能变更日志 Bottom Sheet
class DayLogSheet extends StatelessWidget {
  final DateTime date;
  final DailyLog? log;

  const DayLogSheet({super.key, required this.date, required this.log});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final changes = log?.changesList ?? [];

    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Row(
                children: [
                  Text(
                    '📋 ${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            if (log != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    _stat(context, '🍅', '${log!.pomodoroCount}'),
                    const SizedBox(width: 12),
                    _stat(context, '⏱', formatMinutes(log!.totalFocusMinutes)),
                    const SizedBox(width: 12),
                    _stat(context, '💡', '${log!.litCount}'),
                  ],
                ),
              ),
            const Divider(height: 24),
            Expanded(
              child: changes.isEmpty
                  ? Center(
                      child: Text(
                        l10n.dashNoChange,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: changes.length,
                      itemBuilder: (context, index) {
                        final c = changes[index];
                        return _changeTile(context, c);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _stat(BuildContext context, String icon, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$icon $value',
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _changeTile(BuildContext context, Map<String, dynamic> c) {
    final name = c['name'] ?? '?';
    final action = c['action'] as String? ?? '';
    final level = (c['level'] as num?)?.toInt() ?? 0;
    final time = c['time'] as String? ?? '';

    String actionText;
    IconData icon;
    Color color;
    switch (action) {
      case 'lit':
        actionText = '已点亮 (${MasteryLevelsName(level)})';
        icon = Icons.lightbulb;
        color = Colors.amber.shade700;
      case 'upgrade':
        actionText = '升级 → ${MasteryLevelsName(level)}';
        icon = Icons.trending_up;
        color = Colors.green.shade600;
      case 'delete':
        actionText = '删除节点';
        icon = Icons.delete_outline;
        color = Colors.red.shade400;
      case 'create':
        actionText = '新增节点';
        icon = Icons.add_circle_outline;
        color = Colors.blue.shade400;
      default:
        actionText = action;
        icon = Icons.edit_outlined;
        color = Colors.grey;
    }

    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color, size: 20),
      title: Text(
        '【$name】 $actionText',
        style: const TextStyle(fontSize: 13),
      ),
      trailing: time.isEmpty
          ? null
          : Text(time, style: const TextStyle(fontSize: 12, color: Colors.grey)),
    );
  }
}

String MasteryLevelsName(int level) {
  const names = ['未定级', '了解', '熟悉', '熟练', '精通'];
  return names[level.clamp(0, 4)];
}

/// 展示某日技能日志
void showDayLogSheet(
  BuildContext context, {
  required DateTime date,
  required DailyLog? log,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => DayLogSheet(date: date, log: log),
  );
}
