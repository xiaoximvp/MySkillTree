import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/utils/date_utils.dart';

/// GitHub 风格全年热力图
/// 53 列（周）× 7 行（星期），横向可滚动，默认定位到最近（今天在最右）
class HeatmapWidget extends StatefulWidget {
  /// dateKey -> 当日学习分钟数
  final Map<int, int> data;

  /// 点击日期回调（传入 DateTime）
  final void Function(DateTime date)? onDateTap;

  const HeatmapWidget({super.key, required this.data, this.onDateTap});

  @override
  State<HeatmapWidget> createState() => _HeatmapWidgetState();
}

class _HeatmapWidgetState extends State<HeatmapWidget> {
  static const double _cell = 13;
  static const double _gap = 3;
  static const double _leftPad = 30;
  static const double _topPad = 18;

  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    // 默认滚动到最右（今天），同时可左滑查看过往数据
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 计算 53 周范围：从今天所在周往回推 52 周
    final today = DateTime.now();
    final startOfWeek = weekStart(today);
    final startDate = startOfWeek.subtract(const Duration(days: 52 * 7));

    final width = _leftPad + 53 * (_cell + _gap);
    final height = _topPad + 7 * (_cell + _gap);

    return SingleChildScrollView(
      controller: _scroll,
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: width,
        height: height,
        child: GestureDetector(
          onTapUp: (details) {
            final local = details.localPosition;
            final col = ((local.dx - _leftPad) / (_cell + _gap)).floor();
            final row = ((local.dy - _topPad) / (_cell + _gap)).floor();
            if (col < 0 || col >= 53 || row < 0 || row >= 7) return;
            final date = startDate.add(Duration(days: col * 7 + row));
            widget.onDateTap?.call(date);
          },
          child: CustomPaint(
            painter: _HeatmapPainter(
              data: widget.data,
              startDate: startDate,
              today: today,
              isDark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
      ),
    );
  }
}

class _HeatmapPainter extends CustomPainter {
  final Map<int, int> data;
  final DateTime startDate;
  final DateTime today;
  final bool isDark;

  _HeatmapPainter({
    required this.data,
    required this.startDate,
    required this.today,
    required this.isDark,
  });

  static const double _cell = 13;
  static const double _gap = 3;
  static const double _leftPad = 30;
  static const double _topPad = 18;

  int _level(int minutes) {
    if (minutes <= 0) return 0;
    if (minutes < 15) return 1;
    if (minutes < 30) return 2;
    if (minutes < 60) return 3;
    return 4;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final todayKey = dateKeyOf(today);

    // 月份标签
    final monthPaint = TextPainter(
      text: TextSpan(
        text: '',
        style: TextStyle(
          fontSize: 9,
          color: isDark ? Colors.white54 : Colors.black45,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    // 在每周首列标注月份（仅当该周跨月时）
    var lastMonth = -1;
    for (var col = 0; col < 53; col++) {
      final date = startDate.add(Duration(days: col * 7));
      if (date.month != lastMonth) {
        lastMonth = date.month;
        monthPaint.text = TextSpan(
          text: '${date.month}月',
          style: TextStyle(
            fontSize: 9,
            color: isDark ? Colors.white54 : Colors.black45,
          ),
        );
        monthPaint.layout();
        monthPaint.paint(canvas, Offset(_leftPad + col * (_cell + _gap), 2));
      }
    }

    // 星期标签
    final wdPaint = TextPainter(
      textDirection: TextDirection.ltr,
      text: const TextSpan(text: '', style: TextStyle(fontSize: 8)),
    );
    const wdLabels = ['一', '三', '五', '日'];
    const wdRows = [0, 2, 4, 6];
    for (var i = 0; i < wdLabels.length; i++) {
      wdPaint.text = TextSpan(
        text: wdLabels[i],
        style: TextStyle(
          fontSize: 8,
          color: isDark ? Colors.white38 : Colors.black38,
        ),
      );
      wdPaint.layout();
      wdPaint.paint(
        canvas,
        Offset(4, _topPad + wdRows[i] * (_cell + _gap) + 3),
      );
    }

    // 绘制格子
    for (var col = 0; col < 53; col++) {
      for (var row = 0; row < 7; row++) {
        final date = startDate.add(Duration(days: col * 7 + row));
        final key = dateKeyOf(date);
        final x = _leftPad + col * (_cell + _gap);
        final y = _topPad + row * (_cell + _gap);
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, _cell, _cell),
          Radius.circular(3),
        );

        // 今天：即使无数据也绘制并高亮描边
        if (key == todayKey) {
          final minutes = data[key] ?? 0;
          final fill = minutes > 0
              ? AppPalette.heatmapLevels[_level(minutes)]
              : (isDark ? Colors.white24 : Colors.black12);
          canvas.drawRRect(rect, Paint()..color = fill);
          canvas.drawRRect(
            rect,
            Paint()
              ..color = AppPalette.primary
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5,
          );
          continue;
        }
        if (key > todayKey) {
          // 未来不画
          continue;
        }
        final lv = _level(data[key] ?? 0);
        canvas.drawRRect(rect, Paint()..color = AppPalette.heatmapLevels[lv]);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatmapPainter old) {
    return old.data != data || old.startDate != startDate;
  }
}
