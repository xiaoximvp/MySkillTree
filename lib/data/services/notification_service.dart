import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../repositories/settings_repository.dart';

/// 本地通知服务（番茄钟结束时提醒）
///
/// 设计：番茄钟运行期 App 处于前台（支持保持亮屏），
/// 到点提醒由计时器回调本服务的 [show] 触发，避免后台调度复杂度。
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'skillforge_pomodoro';
  static const _channelName = '番茄钟提醒';

  Future<void> init() async {
    if (_initialized) return;
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings);
    _initialized = true;
  }

  /// 请求通知权限（Android 13+ 运行时权限）
  Future<bool> requestPermission() async {
    if (!Platform.isAndroid) return true;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    return granted ?? true;
  }

  /// 立即显示通知
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!SettingsRepository.instance.notificationEnabled) return;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: '番茄钟专注与休息提醒',
        importance: Importance.high,
        priority: Priority.high,
        enableVibration: true,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    await _plugin.show(id, title, body, details);
  }

  /// 取消全部通知
  Future<void> cancelAll() => _plugin.cancelAll();
}
