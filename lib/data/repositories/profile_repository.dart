import 'package:objectbox/objectbox.dart';

import '../../core/constants/app_constants.dart';
import '../models/skill_node.dart';
import '../models/user_profile.dart';
import '../objectbox/objectbox_service.dart';
import 'skill_repository.dart';

/// 用户档案仓库（单例档案：查询获取，不存在则创建）
class ProfileRepository {
  ProfileRepository._();
  static final ProfileRepository instance = ProfileRepository._();

  Box<UserProfile> get _box => ObjectBoxService.instance.profileBox!;

  bool get isAvailable => ObjectBoxService.instance.profileBox != null;

  UserProfile getOrCreate() {
    final list = _box.getAll();
    if (list.isNotEmpty) return list.first;
    final p = UserProfile()..createdAt = DateTime.now().millisecondsSinceEpoch;
    _box.put(p);
    return p;
  }

  void save(UserProfile profile) {
    profile.updatedAt = DateTime.now().millisecondsSinceEpoch;
    _box.put(profile);
  }

  /// 本地公式计算五维属性
  /// 规则：按已点亮节点的分类权重 × 等级加权求和，归一化到 0-100
  /// 满分基准：8 个「精通」级叶子技能 ≈ 100（让少量技能也能直观体现差异）
  Map<String, double> computeLocalRadar() {
    final values = {
      'logic': 0.0,
      'creativity': 0.0,
      'execution': 0.0,
      'communication': 0.0,
      'focus': 0.0,
    };
    final nodes = SkillRepository.instance.getLitPersonalNodes();
    if (nodes.isEmpty) return values;

    for (final node in nodes) {
      final level = node.effectiveLevel; // 1-4
      if (level <= 0) continue;
      final w = RadarDimensions.categoryWeights[node.category ?? ''] ??
          RadarDimensions.defaultWeights;
      // 叶子技能权重更高（越细分越代表能力）
      final nodeWeight = node.level >= 2 ? 1.0 : 0.6;
      for (var i = 0; i < 5; i++) {
        values[RadarDimensions.keys[i]] =
            values[RadarDimensions.keys[i]]! + w[i] * level * nodeWeight;
      }
    }

    // 归一化到 0-100（满分基准：8 个精通叶子技能）
    final maxPossible = 8 * 4.0;
    final result = <String, double>{};
    for (final k in RadarDimensions.keys) {
      final v = values[k]! / maxPossible * 100;
      result[k] = v.clamp(5.0, 100.0);
    }
    return result;
  }

  /// 组装 AI 分析的技能摘要文本
  String buildSkillSummaryForAi() {
    final nodes = SkillRepository.instance.getLitPersonalNodes();
    if (nodes.isEmpty) return '（暂无已点亮技能）';
    final byCategory = <String, List<SkillNode>>{};
    for (final n in nodes) {
      byCategory.putIfAbsent(n.category ?? '其他', () => []).add(n);
    }
    final buf = StringBuffer();
    byCategory.forEach((category, list) {
      final parts = list
          .map((n) => '${n.name}(${_levelName(n.effectiveLevel)})')
          .join(', ');
      buf.writeln('- $category：$parts');
    });
    return buf.toString();
  }

  static String _levelName(int level) {
    return MasteryLevels.names[level.clamp(0, 4)];
  }
}
