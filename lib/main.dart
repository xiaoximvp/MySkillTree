import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/generated/app_localizations.dart';
import 'core/providers.dart';
import 'core/theme/app_theme.dart';
import 'data/objectbox/objectbox_service.dart';
import 'data/repositories/achievement_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/skill_repository.dart';
import 'data/services/notification_service.dart';
import 'features/home/home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. 设置存储（shared_preferences）
  await SettingsRepository.instance.init();

  // 2. 数据库（ObjectBox）——移动端失败会抛出
  final dbOk = await ObjectBoxService.instance.initialize();

  // 3. 通知服务
  try {
    await NotificationService.instance.init();
  } catch (_) {}

  runApp(
    ProviderScope(
      child: SkillForgeApp(dbOk: dbOk),
    ),
  );
}

/// 应用根组件（带初始化状态）
class SkillForgeApp extends ConsumerStatefulWidget {
  final bool dbOk;
  const SkillForgeApp({super.key, required this.dbOk});

  @override
  ConsumerState<SkillForgeApp> createState() => _SkillForgeAppState();
}

class _SkillForgeAppState extends ConsumerState<SkillForgeApp> {
  @override
  void initState() {
    super.initState();
    // 标记数据库状态
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(dbReadyProvider.notifier).state = widget.dbOk;
    });
    // 后台异步种子导入（不阻塞首帧）
    _seedIfNeeded();
  }

  Future<void> _seedIfNeeded() async {
    if (!widget.dbOk) return;
    try {
      await SkillRepository.instance.seedHumanTreeFromAsset();
      AchievementRepository.instance.seedIfNeeded();
    } catch (e) {
      debugPrint('种子导入异常: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(languageProvider);
    final themeMode = ref.watch(themeModeProvider);

    final ThemeMode mode;
    switch (themeMode) {
      case 'light':
        mode = ThemeMode.light;
      case 'dark':
        mode = ThemeMode.dark;
      default:
        mode = ThemeMode.system;
    }

    return MaterialApp(
      title: 'MySkillTree',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      locale: Locale(language),
      supportedLocales: const [Locale('zh'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const HomePage(),
    );
  }
}
