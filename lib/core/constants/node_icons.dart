import 'package:flutter/material.dart';

/// 热门技能图标（Material 单色图标，可跟随节点颜色 tint）
///
/// SkillNode.icon 字段存图标名（如 'code'）；旧数据存 emoji（如 '💻'）。
/// 通过 [resolve] 判断：能解析到 Material 图标则用 IconData，否则按 emoji 文本显示。
class NodeIcons {
  NodeIcons._();

  /// 热门图标列表（名称 → IconData）
  static const Map<String, IconData> popular = {
    'code': Icons.code,
    'computer': Icons.computer,
    'phone_android': Icons.phone_android,
    'book': Icons.auto_stories,
    'palette': Icons.palette,
    'music_note': Icons.music_note,
    'photo_camera': Icons.photo_camera,
    'science': Icons.science,
    'fitness_center': Icons.fitness_center,
    'business_center': Icons.business_center,
    'language': Icons.language,
    'home': Icons.home,
    'favorite': Icons.favorite,
    'star': Icons.star,
    'rocket_launch': Icons.rocket_launch,
    'psychology': Icons.psychology,
    'brush': Icons.brush,
    'build': Icons.build,
    'school': Icons.school,
    'work': Icons.work,
    'gavel': Icons.gavel,
    'restaurant': Icons.restaurant,
    'flight': Icons.flight,
    'directions_car': Icons.directions_car,
    'eco': Icons.eco,
    'attach_money': Icons.attach_money,
    'campaign': Icons.campaign,
    'movie': Icons.movie,
    'smart_toy': Icons.smart_toy,
    'design_services': Icons.design_services,
    'translate': Icons.translate,
    'trending_up': Icons.trending_up,
    // 七域分类补充图标
    'self_improvement': Icons.self_improvement,
    'health_and_safety': Icons.health_and_safety,
    'group': Icons.group,
    'spa': Icons.spa,
    'savings': Icons.savings,
    'account_balance': Icons.account_balance,
    'forum': Icons.forum,
    'fact_check': Icons.fact_check,
    'timeline': Icons.timeline,
    'track_changes': Icons.track_changes,
    'menu_book': Icons.menu_book,
    'emoji_objects': Icons.emoji_objects,
    'insights': Icons.insights,
    'healing': Icons.healing,
    'directions_run': Icons.directions_run,
    'edit_note': Icons.edit_note,
    'record_voice_over': Icons.record_voice_over,
    'balance': Icons.balance,
    'psychology_alt': Icons.psychology_alt,
    'handshake': Icons.handshake,
    'camera': Icons.camera_alt,
    'theater_comedy': Icons.theater_comedy,
    'restaurant_menu': Icons.restaurant_menu,
    'bedtime': Icons.bedtime,
    'monitor_heart': Icons.monitor_heart,
    'architecture': Icons.architecture,
    'calculate': Icons.calculate,
    'biotech': Icons.biotech,
    'block': Icons.block,
    'explore': Icons.explore,
    'handyman': Icons.handyman,
    'battery_charging_full': Icons.battery_charging_full,
    'repeat': Icons.repeat,
  };

  /// 解析图标：Material 图标名 → IconData；emoji/未知 → null
  static IconData? resolve(String? icon) {
    if (icon == null || icon.isEmpty) return null;
    return popular[icon];
  }

  /// 判断是否为 emoji（用于兼容旧数据）
  static bool isEmoji(String icon) {
    if (icon.length > 4) return false;
    final code = icon.codeUnitAt(0);
    // emoji 一般在高位 Unicode 平面或特殊符号区
    return code > 0x2000;
  }
}
