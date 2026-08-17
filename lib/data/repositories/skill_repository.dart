import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:objectbox/objectbox.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/json_utils.dart';
import '../../objectbox.g.dart' show SkillNode_;
import '../models/skill_node.dart';
import '../objectbox/objectbox_service.dart';
import 'settings_repository.dart';

/// 技能仓库：双树（人类树 + 个人树）核心数据操作
class SkillRepository {
  SkillRepository._();
  static final SkillRepository instance = SkillRepository._();

  final _uuid = const Uuid();

  Box<SkillNode> get _box => ObjectBoxService.instance.skillBox!;

  bool get isAvailable => ObjectBoxService.instance.skillBox != null;

  // ==================== 种子导入 ====================

  /// 当前人类树种子版本（七域分类法 v3：含节点说明与建议）
  static const int _humanTreeSeedVersion = 3;

  /// 从 assets 导入人类技能树（幂等；版本变化时重置旧数据）
  Future<bool> seedHumanTreeFromAsset() async {
    if (!isAvailable) return false;
    final settings = SettingsRepository.instance;
    if (settings.seedVersion >= _humanTreeSeedVersion) return true;

    // 版本变化：清空旧的人类树节点（含已借用的旧节点），重新导入
    final oldHuman = _box
        .query(SkillNode_.isHumanTree.equals(true))
        .build()
        .find();
    if (oldHuman.isNotEmpty) {
      _box.removeMany(oldHuman.map((n) => n.id).toList());
    }

    try {
      final raw = await rootBundle.loadString(
        'assets/data/human_skill_tree.json',
      );
      // isolate 解析 + 展平，避免主线程卡顿
      final flatList = await compute(_parseHumanTree, raw);
      final now = DateTime.now().millisecondsSinceEpoch;
      final nodes = flatList
          .map(
            (e) => SkillNode.fromJson(e)
              ..isHumanTree = true
              ..createdAt = now
              ..updatedAt = now,
          )
          .toList();
      _box.putMany(nodes); // 批量单事务写入
      settings.seedVersion = _humanTreeSeedVersion;
      settings.seeded = true;
      return true;
    } catch (e) {
      debugPrint('种子导入失败: $e');
      return false;
    }
  }

  /// isolate 内解析人类树 JSON 并展平
  static List<Map<String, dynamic>> _parseHumanTree(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is! List) return [];
    return JsonUtils.flattenTree(decoded);
  }

  // ==================== 查询 ====================

  /// 全部节点（按 sortOrder 排序）
  List<SkillNode> getAllNodes() {
    final q = _box.query().order(SkillNode_.sortOrder).build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 人类树节点（只读参考库）
  List<SkillNode> getHumanTreeNodes() {
    final q = _box
        .query(SkillNode_.isHumanTree.equals(true))
        .order(SkillNode_.sortOrder)
        .build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 个人树节点
  List<SkillNode> getPersonalTreeNodes() {
    final q = _box
        .query(SkillNode_.inPersonalTree.equals(true))
        .order(SkillNode_.sortOrder)
        .build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 按 nodeId 查询
  SkillNode? getByNodeId(String nodeId) {
    final q = _box.query(SkillNode_.nodeId.equals(nodeId)).build();
    final r = q.findFirst();
    q.close();
    return r;
  }

  /// 获取根节点列表
  List<SkillNode> getRootNodes({required bool personal}) {
    final cond = personal
        ? (SkillNode_.inPersonalTree.equals(true) &
              SkillNode_.parentId.isNull())
        : (SkillNode_.isHumanTree.equals(true) & SkillNode_.parentId.isNull());
    final q = _box.query(cond).order(SkillNode_.sortOrder).build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 获取某节点的子节点（parentId 为 null 时查询根）
  List<SkillNode> getChildren(String? parentId, {required bool personal}) {
    var cond = SkillNode_.parentId.equals(parentId ?? '');
    if (personal) {
      cond = cond & SkillNode_.inPersonalTree.equals(true);
    }
    final q = _box.query(cond).order(SkillNode_.sortOrder).build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 默认大类 nodeId
  static const String defaultCategoryId = 'personal_default';

  /// 确保个人树存在根大类；空树时创建「默认」大类
  /// 同时修复孤儿节点（借用节点 parentId 指向人类树父节点，导致两级页面下无法显示/操作）
  /// 返回当前第一个根大类
  SkillNode ensureDefaultCategory() {
    var roots = getRootNodes(personal: true);
    if (roots.isEmpty) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final node = SkillNode(
        nodeId: defaultCategoryId,
        name: '默认',
        icon: '📁',
        level: 0,
        category: '默认',
        isHumanTree: false,
        inPersonalTree: true,
        isCustom: true,
        createdAt: now,
        updatedAt: now,
      );
      _box.put(node);
      roots = getRootNodes(personal: true);
    }
    final defaultCat = roots.first;

    // 修复孤儿节点：inPersonalTree 但 parentId 不指向个人树节点 → 挂到默认大类下
    final allPersonal = getPersonalTreeNodes();
    final personalIds = allPersonal.map((n) => n.nodeId).toSet();
    for (final n in allPersonal) {
      if (n.parentId != null && !personalIds.contains(n.parentId)) {
        final fixed = n.copyWith(
          parentId: defaultCat.nodeId,
          level: 1,
          updatedAt: DateTime.now().millisecondsSinceEpoch,
        );
        _box.put(fixed);
      }
    }
    return defaultCat;
  }

  /// 组装完整树结构 Map（nodeId 到节点）
  Map<String, SkillNode> buildNodeMap(List<SkillNode> nodes) {
    return {for (final n in nodes) n.nodeId: n};
  }

  // ==================== 增删改 ====================

  /// 新建节点
  SkillNode createNode({
    required String name,
    String? icon,
    String? parentId,
    String? category,
    int level = 0,
    int colorValue = 0,
    bool isCustom = true,
  }) {
    final now = DateTime.now().millisecondsSinceEpoch;
    // 同级排序：父节点相同的子节点中最大 sortOrder + 1（保证拖拽排序有效）
    var sortOrder = 0;
    if (parentId != null) {
      final siblings = getChildren(parentId, personal: true);
      for (final s in siblings) {
        if (s.sortOrder >= sortOrder) sortOrder = s.sortOrder + 1;
      }
    }
    final node = SkillNode(
      nodeId: _uuid.v4(),
      name: name,
      icon: icon,
      parentId: parentId,
      level: level,
      category: category,
      isHumanTree: false,
      inPersonalTree: true,
      isCustom: isCustom,
      colorValue: colorValue,
      sortOrder: sortOrder,
      createdAt: now,
      updatedAt: now,
    );
    _box.put(node);
    return node;
  }

  /// 借用人类树节点到个人树（仅更新标记，不复制数据）
  /// 借用父节点时，级联借用其所有人类树子孙节点
  SkillNode? borrowNode(String nodeId) {
    final node = getByNodeId(nodeId);
    if (node == null) return null;
    final now = DateTime.now().millisecondsSinceEpoch;
    // 收集该节点及其人类树子孙
    final toBorrow = <SkillNode>[];
    final stack = [nodeId];
    final visited = <String>{};
    while (stack.isNotEmpty) {
      final cur = stack.removeLast();
      if (!visited.add(cur)) continue;
      final n = getByNodeId(cur);
      if (n == null) continue;
      toBorrow.add(n);
      // 子节点（人类树，通过 parentId）
      final children = _box
          .query(
            SkillNode_.parentId.equals(cur) &
                SkillNode_.isHumanTree.equals(true),
          )
          .build()
          .find();
      for (final c in children) {
        stack.add(c.nodeId);
      }
    }
    for (final n in toBorrow) {
      final updated = n.copyWith(inPersonalTree: true, updatedAt: now);
      _box.put(updated);
    }
    return getByNodeId(nodeId);
  }

  /// 从个人树移除借用（取消借用）——只移除个人树标记
  void unborrowNode(String nodeId) {
    final node = getByNodeId(nodeId);
    if (node == null) return;
    final updated = node.copyWith(
      inPersonalTree: false,
      isLit: false,
      masteryLevel: 0,
      isTestBased: false,
      testLevel: null,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _box.put(updated);
  }

  /// 手动定级（点亮）
  SkillNode rateManually(String nodeId, int masteryLevel) {
    final node = getByNodeId(nodeId)!;
    final updated = node.copyWith(
      isLit: masteryLevel > 0,
      masteryLevel: masteryLevel,
      isTestBased: false,
      testLevel: null,
      inPersonalTree: true,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _box.put(updated);
    return updated;
  }

  /// 测试定级
  SkillNode rateByTest(String nodeId, int testLevel) {
    final node = getByNodeId(nodeId)!;
    final updated = node.copyWith(
      isLit: testLevel > 0,
      masteryLevel: 0,
      isTestBased: true,
      testLevel: testLevel,
      inPersonalTree: true,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _box.put(updated);
    return updated;
  }

  /// 取消点亮（回到未定级）
  SkillNode unlight(String nodeId) {
    final node = getByNodeId(nodeId)!;
    final updated = node.copyWith(
      isLit: false,
      masteryLevel: 0,
      isTestBased: false,
      testLevel: null,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _box.put(updated);
    return updated;
  }

  /// 更新节点基本信息
  SkillNode updateNode(
    String nodeId, {
    String? name,
    String? icon,
    String? category,
    String? description,
    String? studyAdvice,
    int? colorValue,
  }) {
    final node = getByNodeId(nodeId)!;
    final updated = node.copyWith(
      name: name,
      icon: icon,
      category: category,
      description: description,
      studyAdvice: studyAdvice,
      colorValue: colorValue,
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    _box.put(updated);
    return updated;
  }

  /// 删除节点（级联删除子孙）
  int deleteNodeWithChildren(String nodeId) {
    final toDelete = <SkillNode>[];
    final stack = [nodeId];
    while (stack.isNotEmpty) {
      final cur = stack.removeLast();
      final node = getByNodeId(cur);
      if (node == null) continue;
      toDelete.add(node);
      for (final child in getChildren(cur, personal: false)) {
        stack.add(child.nodeId);
      }
    }
    for (final n in toDelete) {
      _box.remove(n.id);
    }
    return toDelete.length;
  }

  /// 交换同级相邻节点的排序（拖拽排序）
  void swapOrder(String nodeIdA, String nodeIdB) {
    final a = getByNodeId(nodeIdA);
    final b = getByNodeId(nodeIdB);
    if (a == null || b == null || a.parentId != b.parentId) return;

    // 取同级节点当前顺序，交换位置后按新顺序重新分配 sortOrder
    final siblings = getChildren(a.parentId, personal: true);
    final idxA = siblings.indexWhere((n) => n.nodeId == nodeIdA);
    final idxB = siblings.indexWhere((n) => n.nodeId == nodeIdB);
    if (idxA < 0 || idxB < 0) return;

    final tmp = siblings[idxA];
    siblings[idxA] = siblings[idxB];
    siblings[idxB] = tmp;

    for (var i = 0; i < siblings.length; i++) {
      final n = siblings[i];
      if (n.sortOrder != i) {
        _box.put(
          n.copyWith(
            sortOrder: i,
            updatedAt: DateTime.now().millisecondsSinceEpoch,
          ),
        );
      }
    }
  }

  /// 统计：个人树已点亮节点数（叶子优先口径）
  int countLitNodes({bool leafOnly = true}) {
    final cond =
        SkillNode_.inPersonalTree.equals(true) & SkillNode_.isLit.equals(true);
    final q = _box.query(cond).build();
    final nodes = q.find();
    q.close();
    if (!leafOnly) return nodes.length;
    // 叶子 = 没有子节点的节点
    final nodeIds = nodes.map((n) => n.nodeId).toSet();
    var leafCount = 0;
    for (final n in nodes) {
      if (!nodeIds.contains(n.parentId)) leafCount++;
    }
    return leafCount;
  }

  /// 统计：个人树总节点数
  int countPersonalNodes() {
    return _box.query(SkillNode_.inPersonalTree.equals(true)).build().count();
  }

  /// 全部点亮节点（AI 分析用）
  List<SkillNode> getLitPersonalNodes() {
    final cond =
        SkillNode_.inPersonalTree.equals(true) & SkillNode_.isLit.equals(true);
    final q = _box.query(cond).order(SkillNode_.masteryLevel).build();
    final r = q.find();
    q.close();
    return r;
  }

  /// 从 JSON 批量导入节点（个人树），返回导入数量
  int importNodes(List<Map<String, dynamic>> flatNodes) {
    final now = DateTime.now().millisecondsSinceEpoch;
    // 按父节点分组分配递增 sortOrder，保证同级顺序正确且可拖拽排序
    final orderByParent = <String?, int>{};
    final nodes = flatNodes.map((e) {
      final parentId = e['parentId'] as String?;
      final sortOrder = (orderByParent[parentId] ?? 0);
      orderByParent[parentId] = sortOrder + 1;
      return SkillNode.fromJson(e)
        ..inPersonalTree = true
        ..sortOrder = sortOrder
        ..createdAt = now
        ..updatedAt = now;
    }).toList();
    _box.putMany(nodes);
    return nodes.length;
  }
}
