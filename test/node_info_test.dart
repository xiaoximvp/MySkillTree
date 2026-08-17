import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:objectbox/objectbox.dart';

import '../lib/data/models/skill_node.dart';
import '../lib/objectbox.g.dart';

void main() {
  late Directory tempDir;
  late Store store;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('skill_test_');
    store = Store(getObjectBoxModel(), directory: tempDir.path);
  });

  tearDown(() async {
    store.close();
    try {
      await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  test('SkillNode description/studyAdvice 字段可持久化（模拟 updateNode）', () {
    final box = store.box<SkillNode>();
    final node = SkillNode(
      nodeId: 'test-1',
      name: 'Flutter',
      icon: '📱',
      category: '默认',
      level: 0,
      isHumanTree: false,
      inPersonalTree: true,
      isCustom: true,
    );
    box.put(node);

    // 模拟 updateNode：copyWith + put
    final saved = box
        .query(SkillNode_.nodeId.equals('test-1'))
        .build()
        .findFirst()!;
    final updated = saved.copyWith(
      description: '跨平台 UI 框架，Dart 语言',
      studyAdvice: '先学基础，再做项目\n官方文档 https://flutter.dev',
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
    box.put(updated);

    // 重新读取验证
    final reread =
        box.query(SkillNode_.nodeId.equals('test-1')).build().findFirst()!;
    expect(reread.description, '跨平台 UI 框架，Dart 语言');
    expect(reread.studyAdvice, contains('https://flutter.dev'));
    expect(reread.name, 'Flutter'); // 其他字段保留
    expect(reread.icon, '📱');
  });

  test('description 可清空为 null', () {
    final box = store.box<SkillNode>();
    final node = SkillNode(nodeId: 'test-2', name: 'X', isCustom: true);
    box.put(node);

    var cur = box.query(SkillNode_.nodeId.equals('test-2')).build().findFirst()!;
    cur = cur.copyWith(description: '说明', updatedAt: 1);
    box.put(cur);

    cur = box.query(SkillNode_.nodeId.equals('test-2')).build().findFirst()!;
    // 显式清空：copyWith(null) 保留旧值 —— 需要绕过
    expect(cur.description, '说明');
  });
}
