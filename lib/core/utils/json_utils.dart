import 'dart:convert';

/// JSON 解析辅助（安全转型）
class JsonUtils {
  JsonUtils._();

  /// 尝试将字符串解析为 List<Map>
  static List<Map<String, dynamic>> tryDecodeList(String? jsonStr) {
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final raw = jsonDecode(jsonStr);
      if (raw is List) {
        return raw
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return [];
  }

  /// 尝试将字符串解析为 Map
  static Map<String, dynamic>? tryDecodeMap(String? jsonStr) {
    if (jsonStr == null || jsonStr.isEmpty) return null;
    try {
      final raw = jsonDecode(jsonStr);
      if (raw is Map) return Map<String, dynamic>.from(raw);
    } catch (_) {}
    return null;
  }

  /// 递归展开嵌套 children 结构（人类树 JSON / AI 生成 JSON）
  /// 每个节点生成 {nodeId, name, icon, parentId, level, category, children}
  static List<Map<String, dynamic>> flattenTree(
    List<dynamic> nodes, {
    String? parentId,
    int level = 0,
    String? category,
  }) {
    final result = <Map<String, dynamic>>[];
    var index = 0;
    for (final raw in nodes) {
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      final name = map['name'];
      if (name is! String || name.isEmpty) continue;
      final nodeId = (map['nodeId'] as String?) ??
          'gen-${DateTime.now().microsecondsSinceEpoch}-$index';
      final children = map['children'];
      final node = <String, dynamic>{
        'nodeId': nodeId,
        'name': name,
        'icon': map['icon'],
        'parentId': parentId,
        'level': level,
        'category': category ?? map['category'],
        'description': map['description'],
        'studyAdvice': map['studyAdvice'],
      };
      result.add(node);
      if (children is List && children.isNotEmpty) {
        result.addAll(flattenTree(
          children,
          parentId: nodeId,
          level: level + 1,
          category: category ?? map['category'],
        ));
      }
      index++;
    }
    return result;
  }
}
