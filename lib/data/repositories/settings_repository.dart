import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/prefs_keys.dart';

/// 设置仓库：基于 shared_preferences 的轻量键值存储
class SettingsRepository {
  static final SettingsRepository _instance = SettingsRepository._();
  SettingsRepository._();
  static SettingsRepository get instance => _instance;

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _p {
    final p = _prefs;
    if (p == null) {
      throw StateError('SettingsRepository 未初始化，请先调用 init()');
    }
    return p;
  }

  // ---- 通用读写 ----
  String? getString(String key) => _p.getString(key);
  void setString(String key, String value) => _p.setString(key, value);
  void removeKey(String key) => _p.remove(key);
  int? getInt(String key) => _p.getInt(key);
  void setInt(String key, int value) => _p.setInt(key, value);
  bool? getBool(String key) => _p.getBool(key);
  void setBool(String key, bool value) => _p.setBool(key, value);

  // ---- 语言 ----
  String get language => _p.getString(PrefsKeys.language) ?? 'zh';
  set language(String v) => _p.setString(PrefsKeys.language, v);

  // ---- 主题 ----
  String get themeMode => _p.getString(PrefsKeys.themeMode) ?? 'system';
  set themeMode(String v) => _p.setString(PrefsKeys.themeMode, v);

  // ---- 隐藏未点亮 ----
  bool get hideUnlit => _p.getBool(PrefsKeys.hideUnlit) ?? false;
  set hideUnlit(bool v) => _p.setBool(PrefsKeys.hideUnlit, v);

  // ---- AI 配置（默认 DeepSeek，OpenAI 兼容接口均可）----
  String get apiKey => _p.getString(PrefsKeys.apiKey) ?? '';
  set apiKey(String v) => _p.setString(PrefsKeys.apiKey, v);

  String get aiBaseUrl =>
      _p.getString(PrefsKeys.aiBaseUrl) ?? 'https://api.deepseek.com/v1';
  set aiBaseUrl(String v) => _p.setString(PrefsKeys.aiBaseUrl, v);

  String get aiModel => _p.getString(PrefsKeys.aiModel) ?? 'deepseek-chat';
  set aiModel(String v) => _p.setString(PrefsKeys.aiModel, v);

  String get customPromptTemplate =>
      _p.getString(PrefsKeys.customPromptTemplate) ?? '';
  set customPromptTemplate(String v) =>
      _p.setString(PrefsKeys.customPromptTemplate, v);

  bool get hasApiKey => apiKey.isNotEmpty;

  // ---- 番茄钟 ----
  int get pomodoroFocus => _p.getInt(PrefsKeys.pomodoroFocus) ?? 25;
  set pomodoroFocus(int v) => _p.setInt(PrefsKeys.pomodoroFocus, v);

  int get pomodoroBreak => _p.getInt(PrefsKeys.pomodoroBreak) ?? 5;
  set pomodoroBreak(int v) => _p.setInt(PrefsKeys.pomodoroBreak, v);

  bool get keepScreenOn => _p.getBool(PrefsKeys.keepScreenOn) ?? false;
  set keepScreenOn(bool v) => _p.setBool(PrefsKeys.keepScreenOn, v);

  // ---- 通知 ----
  bool get notificationEnabled =>
      _p.getBool(PrefsKeys.notificationEnabled) ?? true;
  set notificationEnabled(bool v) =>
      _p.setBool(PrefsKeys.notificationEnabled, v);

  // ---- 种子导入标记 ----
  bool get seeded => _p.getBool(PrefsKeys.seeded) ?? false;
  set seeded(bool v) => _p.setBool(PrefsKeys.seeded, v);

  /// 已导入的人类树种子版本号（0=未导入/旧版）
  int get seedVersion => _p.getInt(PrefsKeys.seedVersion) ?? 0;
  set seedVersion(int v) => _p.setInt(PrefsKeys.seedVersion, v);
}
