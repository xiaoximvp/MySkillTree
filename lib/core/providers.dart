import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/user_profile.dart';
import '../data/repositories/settings_repository.dart';

/// 数据库是否就绪
final dbReadyProvider = StateProvider<bool>((ref) => false);

/// 当前语言（zh/en）
final languageProvider = StateProvider<String>(
  (ref) => SettingsRepository.instance.language,
);

/// 主题模式（system/light/dark）
final themeModeProvider = StateProvider<String>(
  (ref) => SettingsRepository.instance.themeMode,
);

/// 隐藏未点亮开关
final hideUnlitProvider = StateProvider<bool>(
  (ref) => SettingsRepository.instance.hideUnlit,
);

/// 技能树数据版本号（任何增删改/定级后 +1，通知 UI 刷新）
final skillVersionProvider = StateProvider<int>((ref) => 0);

/// 番茄钟数据版本号
final pomodoroVersionProvider = StateProvider<int>((ref) => 0);

/// 成就数据版本号
final achievementVersionProvider = StateProvider<int>((ref) => 0);

/// 每日日志数据版本号
final dailyLogVersionProvider = StateProvider<int>((ref) => 0);

/// 用户档案版本号
final profileVersionProvider = StateProvider<int>((ref) => 0);

/// 待办数据版本号
final todoVersionProvider = StateProvider<int>((ref) => 0);

/// 用户档案数据流
final profileProvider = StateProvider<UserProfile?>((ref) => null);

/// 通用工具：使 provider 版本号 +1
void bump(ProviderContainer container, StateProvider<int> provider) {
  container.read(provider.notifier).state++;
}
