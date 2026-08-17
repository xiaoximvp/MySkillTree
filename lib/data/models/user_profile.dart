import 'dart:convert';

import 'package:objectbox/objectbox.dart';

/// 用户档案（单例：首次创建后通过查询获取，避免显式 ID 与 ObjectBox 内部序列冲突）
@Entity()
class UserProfile {
  @Id()
  int id = 0; // 0 = 新对象自动分配 ID

  String nickname = '技能修炼者';
  String? avatarPath; // 本地图片路径
  String bio = '';
  String longTermGoal = '';

  /// 五维雷达图数值 JSON：{"logic":0,"creativity":0,"execution":0,"communication":0,"focus":0}
  String radarJson = '{}';

  /// local=本地公式 / ai=AI 深度分析
  String radarSource = 'local';

  /// AI 增强角标标记
  bool aiEnhanced = false;

  /// AI 生成的评语
  String aiComment = '';

  int createdAt = 0;
  int updatedAt = 0;

  UserProfile();

  /// 读取雷达图数值（缺失维度补 0）
  Map<String, double> get radarValues {
    final Map<String, double> result = {
      'logic': 0,
      'creativity': 0,
      'execution': 0,
      'communication': 0,
      'focus': 0,
    };
    try {
      final raw = jsonDecode(radarJson);
      if (raw is Map) {
        raw.forEach((key, value) {
          if (result.containsKey(key)) {
            result[key] = (value as num?)?.toDouble() ?? 0;
          }
        });
      }
    } catch (_) {}
    return result;
  }

  void setRadar(Map<String, double> values, {required String source}) {
    radarJson = jsonEncode(values.map((k, v) => MapEntry(k, v.round())));
    radarSource = source;
    aiEnhanced = source == 'ai';
    updatedAt = DateTime.now().millisecondsSinceEpoch;
  }
}
