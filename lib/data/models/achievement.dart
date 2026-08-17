import 'package:objectbox/objectbox.dart';

/// 成就
@Entity()
class Achievement {
  @Id()
  int id = 0;

  @Unique()
  String achievementId;

  /// 成就类型：lit_master / focus_master / chain_master / persistence / custom
  @Index()
  String type;

  /// i18n key（标题不存文案，支持双语）
  String titleKey;

  /// i18n key
  String descKey;

  /// 成就图标 emoji
  String icon;

  /// 达成目标值
  int target = 0;

  /// 当前进度（0.0 - 1.0）
  double progress = 0;

  bool isUnlocked = false;
  int? unlockedAt;

  /// 自定义成就条件 JSON（type=custom 时）
  String? configJson;

  /// 当前实际进度数值（用于成就墙展示 x/target）
  int currentValue = 0;

  Achievement({
    required this.achievementId,
    required this.type,
    required this.titleKey,
    required this.descKey,
    required this.icon,
    this.target = 0,
    this.progress = 0,
    this.isUnlocked = false,
    this.unlockedAt,
    this.configJson,
    this.currentValue = 0,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      achievementId: json['achievementId'] as String,
      type: json['type'] as String,
      titleKey: json['titleKey'] as String,
      descKey: json['descKey'] as String,
      icon: json['icon'] as String? ?? '🏆',
      target: (json['target'] as num?)?.toInt() ?? 0,
      progress: (json['progress'] as num?)?.toDouble() ?? 0,
      isUnlocked: json['isUnlocked'] as bool? ?? false,
      unlockedAt: (json['unlockedAt'] as num?)?.toInt(),
      configJson: json['configJson'] as String?,
      currentValue: (json['currentValue'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'achievementId': achievementId,
      'type': type,
      'titleKey': titleKey,
      'descKey': descKey,
      'icon': icon,
      'target': target,
      'progress': progress,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt,
      'configJson': configJson,
      'currentValue': currentValue,
    };
  }
}
