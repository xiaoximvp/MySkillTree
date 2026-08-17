import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../core/utils/date_utils.dart';
import '../../data/repositories/daily_log_repository.dart';
import 'day_log_sheet.dart';
import 'heatmap_widget.dart';

/// 仪表盘：月度汇总 + 全年热力图
class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month, 1);

  @override
  Widget build(BuildContext context) {
    ref.watch(dailyLogVersionProvider);
    ref.watch(pomodoroVersionProvider);
    ref.watch(skillVersionProvider);
    final l10n = AppLocalizations.of(context);
    final logsRepo = DailyLogRepository.instance;

    // 全年数据（用于热力图）
    final today = DateTime.now();
    final startOfWeek = weekStart(today);
    final startDate = startOfWeek.subtract(const Duration(days: 52 * 7));
    final yearLogs = logsRepo.queryRange(startDate, today);
    // 热力图：番茄学习时长为主；当天仅有技能点亮变化（无番茄）时也显示浅色标记
    final heatData = {
      for (final l in yearLogs)
        l.dateKey: l.totalFocusMinutes > 0
            ? l.totalFocusMinutes
            : (l.litCount > 0 ? 10 : 0),
    };

    // 月度汇总
    final monthStartDate = _month;
    final monthEndDate = DateTime(_month.year, _month.month + 1, 0);
    final monthLogs = logsRepo.queryRange(monthStartDate, monthEndDate);
    var monthMinutes = 0;
    var monthLit = 0;
    var monthPomo = 0;
    for (final l in monthLogs) {
      monthMinutes += l.totalFocusMinutes;
      monthLit += l.litCount;
      monthPomo += l.pomodoroCount;
    }

    // 连续学习天数
    final streak = _calcStreak(logsRepo, today);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashTitle),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 月份切换
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () => setState(() {
                  _month = DateTime(_month.year, _month.month - 1, 1);
                }),
              ),
              Text(
                '${_month.year}年${_month.month}月',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: _month.isBefore(DateTime(DateTime.now().year, DateTime.now().month, 1))
                    ? () => setState(() {
                          _month = DateTime(_month.year, _month.month + 1, 1);
                        })
                    : null,
              ),
            ],
          ),
          // 月度汇总卡片
          Row(
            children: [
              _summaryCard(
                icon: '⏱',
                value: formatMinutes(monthMinutes),
                label: l10n.dashMonthTotal,
                color: Colors.blue,
              ),
              const SizedBox(width: 10),
              _summaryCard(
                icon: '💡',
                value: '${monthLit}',
                label: l10n.dashMonthLit,
                color: Colors.amber,
              ),
              const SizedBox(width: 10),
              _summaryCard(
                icon: '🍅',
                value: '${monthPomo}',
                label: l10n.dashMonthPomo,
                color: Colors.redAccent,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // 连续学习
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🔥', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 6),
              Text(
                '${l10n.dashStreak} $streak ${l10n.dashStreakDays}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: 20),
          // 热力图
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '📊 ${l10n.dashTitle}',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const Spacer(),
                      _legend(),
                    ],
                  ),
                  const SizedBox(height: 12),
                  HeatmapWidget(
                    data: heatData,
                    onDateTap: (date) {
                      final log = logsRepo.getByDate(date);
                      showDayLogSheet(
                        context,
                        date: date,
                        log: log,
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _summaryCard({
    required String icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            children: [
              Text(icon, style: const TextStyle(fontSize: 24)),
              const SizedBox(height: 6),
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Theme.of(context).colorScheme.outline),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend() {
    return Row(
      children: [
        Text(
          '少',
          style: TextStyle(
            fontSize: 10,
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
        const SizedBox(width: 4),
        for (var i = 0; i < 5; i++)
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: AppPalette.heatmapLevels[i],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        const SizedBox(width: 4),
        Text(
          '多',
          style: TextStyle(
            fontSize: 10,
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      ],
    );
  }

  /// 计算连续学习天数（从今天往回数，今天无记录则从昨天开始）
  int _calcStreak(DailyLogRepository repo, DateTime today) {
    var streak = 0;
    var day = today;
    // 今天无记录则从昨天开始
    if ((repo.getByDate(today)?.totalFocusMinutes ?? 0) == 0) {
      day = today.subtract(const Duration(days: 1));
    }
    while ((repo.getByDate(day)?.totalFocusMinutes ?? 0) > 0) {
      streak++;
      day = day.subtract(const Duration(days: 1));
      if (streak > 3650) break;
    }
    return streak;
  }
}
