import 'package:flutter/material.dart';

/// 应用配色体系
class AppPalette {
  AppPalette._();

  /// 品牌主色（深空蓝紫，熔炉主题）
  static const Color primary = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color secondary = Color(0xFFF59E0B);

  /// 技能等级渐变（未点亮 → 精通）
  static const List<Color> levelGradient = [
    Color(0xFFE5E7EB), // 0 未点亮（灰）
    Color(0xFF60A5FA), // 1 了解（蓝）
    Color(0xFF34D399), // 2 熟悉（绿）
    Color(0xFFFBBF24), // 3 熟练（琥珀）
    Color(0xFFF87171), // 4 精通（红）
  ];

  /// 测试定级闪电色
  static const Color testAccent = Color(0xFFFACC15);

  /// 热力图 5 级颜色（0 → 最多）
  static const List<Color> heatmapLevels = [
    Color(0xFFEBEDF0), // 0
    Color(0xFF9BE9A8), // 1 浅绿
    Color(0xFF40C463), // 2-3 中绿
    Color(0xFF30A14E), // 4-5 深绿
    Color(0xFF216E39), // ≥6 墨绿
  ];

  /// 雷达图配色
  static const Color radarFill = Color(0x66818CF8);
  static const Color radarStroke = Color(0xFF4F46E5);
  static const Color radarGrid = Color(0xFF9CA3AF);
  static const Color aiEnhancedColor = Color(0xFFF59E0B);

  /// 树连线颜色
  static const Color treeEdge = Color(0xFF9CA3AF);

  /// 暗色主题下的树连线
  static const Color treeEdgeDark = Color(0xFF4B5563);

  /// 人类树节点色
  static const Color humanTreeNode = Color(0xFFE0E7FF);

  /// 节点可选颜色板（8 色，用户新建时选择）
  static const List<Color> nodeColors = [
    Color(0xFF6366F1), // 靛蓝
    Color(0xFF0EA5E9), // 天蓝
    Color(0xFF10B981), // 翠绿
    Color(0xFFF59E0B), // 琥珀
    Color(0xFFEF4444), // 红
    Color(0xFFEC4899), // 粉
    Color(0xFF8B5CF6), // 紫
    Color(0xFF14B8A6), // 青
  ];
}
