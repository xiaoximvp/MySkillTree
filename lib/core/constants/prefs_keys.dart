/// shared_preferences 键名常量
class PrefsKeys {
  static const String language = 'pref_language'; // 'zh' / 'en'
  static const String themeMode =
      'pref_theme_mode'; // 'system' / 'light' / 'dark'
  static const String hideUnlit = 'pref_hide_unlit'; // 隐藏未点亮
  static const String apiKey = 'pref_api_key';
  static const String aiBaseUrl = 'pref_ai_base_url';
  static const String aiModel = 'pref_ai_model';
  static const String pomodoroFocus = 'pref_pomodoro_focus';
  static const String pomodoroBreak = 'pref_pomodoro_break';
  static const String keepScreenOn = 'pref_keep_screen_on';
  static const String notificationEnabled = 'pref_notification_enabled';
  static const String seeded = 'pref_human_tree_seeded_v1'; // 种子导入标记
  static const String seedVersion = 'pref_human_tree_seed_version'; // 种子版本号
  static const String customPromptTemplate = 'pref_ai_prompt_template';
}
