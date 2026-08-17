import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';

/// 五维雷达图
class RadarChart extends StatelessWidget {
  /// 维度名称（长度 5）
  final List<String> dimensions;

  /// 数值（0-100，长度 5）
  final List<double> values;

  /// 是否 AI 增强
  final bool aiEnhanced;

  const RadarChart({
    super.key,
    required this.dimensions,
    required this.values,
    this.aiEnhanced = false,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _RadarPainter(
          dimensions: dimensions,
          values: values,
          aiEnhanced: aiEnhanced,
          isDark: Theme.of(context).brightness == Brightness.dark,
        ),
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  final List<String> dimensions;
  final List<double> values;
  final bool aiEnhanced;
  final bool isDark;

  _RadarPainter({
    required this.dimensions,
    required this.values,
    required this.aiEnhanced,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 8);
    final radius = math.min(size.width, size.height) / 2 - 36;
    final n = 5;

    if (radius <= 20) return;

    // 网格：3 圈同心五边形 + 半径线
    final gridPaint = Paint()
      ..color = isDark ? Colors.white24 : AppPalette.radarGrid.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (var ring = 1; ring <= 3; ring++) {
      final r = radius * ring / 3;
      final path = Path();
      for (var i = 0; i < n; i++) {
        final angle = -math.pi / 2 + i * 2 * math.pi / n;
        final p = Offset(
          center.dx + r * math.cos(angle),
          center.dy + r * math.sin(angle),
        );
        if (i == 0) {
          path.moveTo(p.dx, p.dy);
        } else {
          path.lineTo(p.dx, p.dy);
        }
      }
      path.close();
      canvas.drawPath(path, gridPaint);
    }

    // 半径线
    for (var i = 0; i < n; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / n;
      final p = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(center, p, gridPaint);
    }

    // 数据多边形
    final dataPath = Path();
    for (var i = 0; i < n; i++) {
      final v = (values[i] / 100).clamp(0.0, 1.0).toDouble();
      final angle = -math.pi / 2 + i * 2 * math.pi / n;
      final r = radius * v;
      final p = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        dataPath.moveTo(p.dx, p.dy);
      } else {
        dataPath.lineTo(p.dx, p.dy);
      }
    }
    dataPath.close();

    // 填充（半透明）+ 描边
    final dataColor = aiEnhanced ? AppPalette.aiEnhancedColor : AppPalette.radarStroke;
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = aiEnhanced
            ? AppPalette.aiEnhancedColor.withValues(alpha: 0.25)
            : AppPalette.radarFill
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = dataColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // 顶点圆点
    for (var i = 0; i < n; i++) {
      final v = (values[i] / 100).clamp(0.0, 1.0).toDouble();
      final angle = -math.pi / 2 + i * 2 * math.pi / n;
      final r = radius * v;
      final p = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (v > 0) {
        canvas.drawCircle(p, 4, Paint()..color = dataColor);
      }
    }

    // 维度标签
    for (var i = 0; i < n; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / n;
      final labelR = radius + 24;
      final p = Offset(
        center.dx + labelR * math.cos(angle),
        center.dy + labelR * math.sin(angle),
      );
      final label = i < dimensions.length ? dimensions[i] : '';
      final tp = TextPainter(
        text: TextSpan(
          text: '$label\n${values[i].round()}',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();

      // 对齐到顶点方向
      var dx = p.dx - tp.width / 2;
      var dy = p.dy - tp.height / 2;
      // 边缘约束
      dx = dx.clamp(4, size.width - tp.width - 4).toDouble();
      dy = dy.clamp(0, size.height - tp.height - 4).toDouble();
      tp.paint(canvas, Offset(dx, dy));
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) {
    return old.values != values || old.aiEnhanced != aiEnhanced;
  }
}
