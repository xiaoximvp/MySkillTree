import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/utils/json_utils.dart';
import '../repositories/pomodoro_repository.dart';
import '../repositories/skill_repository.dart';

/// 导入导出服务
class ImportExportService {
  ImportExportService._();
  static final ImportExportService instance = ImportExportService._();

  /// 导出个人技能树为 JSON（让用户选择保存位置，返回文件路径；取消返回空串）
  Future<String> exportPersonalTree() async {
    final nodes = SkillRepository.instance.getPersonalTreeNodes();
    final data = jsonEncode({
      'app': 'skillforge',
      'type': 'personal_skill_tree',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'nodes': nodes.map((n) => n.toExportJson()).toList(),
    });
    final path = await FilePicker.platform.saveFile(
      dialogTitle: '选择导出位置',
      fileName:
          'skillforge_skilltree_${DateTime.now().millisecondsSinceEpoch}.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (path == null) return ''; // 用户取消
    await File(path).writeAsString(data);
    return path;
  }

  /// 导入个人技能树 JSON
  /// 返回导入的节点数量
  Future<int> importPersonalTree() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (result == null || result.files.isEmpty) return -1; // 用户取消
    final file = result.files.first;
    if (file.path == null) return -2; // 无法读取（如 web）

    final raw = await File(file.path!).readAsString();
    final decoded = jsonDecode(raw);
    List<dynamic> nodeList;
    if (decoded is Map && decoded['nodes'] is List) {
      nodeList = decoded['nodes'] as List;
    } else if (decoded is List) {
      nodeList = decoded;
    } else {
      return -3; // 格式错误
    }
    final flat = nodeList
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
    if (flat.isEmpty) return 0;
    return SkillRepository.instance.importNodes(flat);
  }

  /// 导出全部数据（技能树 + 番茄记录 + 成就 + 日志），让用户选择保存位置
  Future<String> exportAll() async {
    final nodes = SkillRepository.instance.getAllNodes();
    final pomodoros = PomodoroRepository.instance.getAll();
    final data = jsonEncode({
      'app': 'skillforge',
      'type': 'full_backup',
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'nodes': nodes.map((n) => n.toExportJson()).toList(),
      'pomodoros': pomodoros.map((p) => p.toJson()).toList(),
    });
    final path = await FilePicker.platform.saveFile(
      dialogTitle: '选择导出位置',
      fileName:
          'skillforge_backup_${DateTime.now().millisecondsSinceEpoch}.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    if (path == null) return ''; // 用户取消
    await File(path).writeAsString(data);
    return path;
  }

  /// 解析导入的 JSON 为展平节点列表（供校验/导入）
  static List<Map<String, dynamic>> parseNodeJson(String rawJson) {
    final decoded = jsonDecode(rawJson);
    if (decoded is List) {
      return JsonUtils.flattenTree(decoded);
    }
    if (decoded is Map) {
      final nodes = decoded['nodes'];
      if (nodes is List) return JsonUtils.flattenTree(nodes);
    }
    return [];
  }
}
