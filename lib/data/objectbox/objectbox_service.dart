import 'dart:io';

import 'package:objectbox/objectbox.dart';
import 'package:path_provider/path_provider.dart';

import '../../objectbox.g.dart' show getObjectBoxModel;
import '../models/achievement.dart';
import '../models/daily_log.dart';
import '../models/pomodoro_record.dart';
import '../models/skill_node.dart';
import '../models/todo_item.dart';
import '../models/user_profile.dart';

/// ObjectBox Store 单例
///
/// 注意：
/// - Store 打开失败（如 Windows 桌面缺少 native 库）时置空，进入「预览模式」
/// - 首次使用前调用 [ObjectBoxService.ensureInitialized()]
class ObjectBoxService {
  static final ObjectBoxService _instance = ObjectBoxService._();
  ObjectBoxService._();

  static ObjectBoxService get instance => _instance;

  Store? _store;
  bool _initialized = false;

  /// 数据库目录（初始化后可用）
  String? dbDirectory;

  bool get isInitialized => _initialized;
  bool get isAvailable => _store != null;

  Store? get store => _store;

  Box<SkillNode>? get skillBox => _store?.box<SkillNode>();
  Box<PomodoroRecord>? get pomodoroBox => _store?.box<PomodoroRecord>();
  Box<Achievement>? get achievementBox => _store?.box<Achievement>();
  Box<DailyLog>? get dailyLogBox => _store?.box<DailyLog>();
  Box<UserProfile>? get profileBox => _store?.box<UserProfile>();
  Box<TodoItem>? get todoBox => _store?.box<TodoItem>();

  /// 初始化 Store（异步，应在 app 启动时调用）
  Future<bool> initialize() async {
    if (_initialized) return _store != null;
    _initialized = true;
    try {
      final dir = await getApplicationSupportDirectory();
      dbDirectory = '${dir.path}/skillforge-db';
      _store = Store(getObjectBoxModel(), directory: dbDirectory);
    } catch (e) {
      // 降级：数据库不可用（如 Windows 桌面缺 native 库）
      if (Platform.isAndroid || Platform.isIOS) {
        rethrow; // 移动端失败属于严重错误，向上抛出
      }
      _store = null;
    }
    return _store != null;
  }

  /// 关闭 Store（应用退出时调用）
  void close() {
    _store?.close();
    _store = null;
    _initialized = false;
  }
}
