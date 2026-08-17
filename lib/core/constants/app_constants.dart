/// 应用全局常量
library;

/// 应用版本信息（每次迭代更新）
class AppInfo {
  static const String version = '1.0.0';
  static const int buildNumber = 11;

  /// 更新日志（简略，展示在设置页版本栏）
  static const List<String> changelog = [
    '1.0.0 · 首个正式版：双树技能 / 番茄专注 / 成长热力图 / 成就 / 五维雷达+AI / 中英双语 / 离线优先',
    '0.10.0 · 修复成就系统失效（监听注册位置）；关于页支持 HTML 图片并排（3 图并排 + 网络图片）',
    '0.9.0 · 人类树节点点开展示说明建议；大类可长按借用；修复借用大类后卡片溢出',
    '0.8.0 · 展示骨架增加根节点（默认点亮）；人类知识库所有节点补齐说明与学习建议',
    '0.7.0 · 修复排序交换不生效；展示骨架移到大类页（展示所有大类）；热力图默认定位到最近',
    '0.6.0 · 人类知识库重构为「七域分类法」（思维/科技/人文/身体/财富/人际/精神，77 个核心技能，含说明与学习建议）',
    '0.5.0 · 排序模式改为点选 2 节点高亮后完成交换；新增「展示骨架」按钮（根节点连接所有点亮节点）',
    '0.4.0 · 修复拖拽排序（新建节点自动分配排序值）、借用父节点级联带子节点、AI 分析对话框空白',
    '0.3.0 · 修复技能点亮/编辑/借用/说明保存失效（数据主键 bug）；大类图标适配新图标；AI 配置下拉溢出修复',
    '0.2.0 · 新增待办功能，技能节点圆形样式+颜色/图标，番茄钟中止记录与手动补录，热力图统计番茄时长，导出自选位置',
    '0.1.0 · 首个版本：双树技能 / 番茄钟 / 仪表盘 / 成就 / AI 分析',
  ];
}

/// 等级定义
class MasteryLevels {
  static const List<String> names = ['未定级', '了解', '熟悉', '熟练', '精通'];
  static const int unlit = 0;
  static const int aware = 1;
  static const int familiar = 2;
  static const int proficient = 3;
  static const int expert = 4;
}

/// 番茄钟默认时长
class PomodoroDefaults {
  static const int focusMinutes = 25;
  static const int breakMinutes = 5;
  static const int minFocus = 15;
  static const int maxFocus = 60;
  static const int minBreak = 5;
  static const int maxBreak = 15;
}

/// 五维属性维度
class RadarDimensions {
  static const List<String> keys = [
    'logic',
    'creativity',
    'execution',
    'communication',
    'focus',
  ];

  /// 本地公式权重：技能等级（1-4）对五个维度的加权
  /// 以技能名称/分类关键词粗略映射维度
  static const Map<String, List<double>> categoryWeights = {
    // [logic, creativity, execution, communication, focus]
    // —— 七域分类法（新版人类树）——
    '思维与元认知': [1.0, 0.6, 0.8, 0.4, 1.0],
    '科学与技术': [1.0, 0.5, 0.9, 0.3, 0.8],
    '人文与艺术': [0.4, 1.0, 0.6, 0.8, 0.6],
    '身体与生命科学': [0.3, 0.4, 0.7, 0.4, 0.7],
    '社会与财富': [0.7, 0.5, 0.9, 0.7, 0.6],
    '人际与领导力': [0.5, 0.5, 0.7, 1.0, 0.6],
    '精神与存在': [0.5, 0.6, 0.7, 0.5, 0.9],
    // —— 旧分类（兼容已借用节点）——
    '信息技术': [1.0, 0.6, 0.8, 0.3, 0.9],
    '艺术设计': [0.4, 1.0, 0.7, 0.5, 0.8],
    '工程技术': [0.9, 0.5, 1.0, 0.3, 0.9],
    '商业管理': [0.7, 0.5, 0.9, 0.8, 0.7],
    '语言沟通': [0.5, 0.4, 0.6, 1.0, 0.7],
    '健康生活': [0.3, 0.4, 0.7, 0.5, 0.8],
    '人文社科': [0.8, 0.7, 0.4, 0.7, 0.6],
    '自然科学': [1.0, 0.5, 0.6, 0.4, 0.9],
    '财务金融': [0.9, 0.4, 0.8, 0.5, 0.8],
    '个人成长': [0.6, 0.6, 0.7, 0.6, 0.9],
  };
  static const List<double> defaultWeights = [0.7, 0.6, 0.7, 0.6, 0.8];
}

/// 成就定义（种子数据，titleKey/descKey 为 i18n key）
class AchievementSeeds {
  static List<Map<String, dynamic>> get all => [
    // 点亮狂人
    for (var i = 0; i < 4; i++)
      {
        'achievementId': 'lit_master_$i',
        'type': 'lit_master',
        'titleKey': 'achievement_lit_master_${i}_title',
        'descKey': 'achievement_lit_master_${i}_desc',
        'icon': '💡',
        'target': [5, 10, 50, 100][i],
      },
    // 专注大师
    for (var i = 0; i < 4; i++)
      {
        'achievementId': 'focus_master_$i',
        'type': 'focus_master',
        'titleKey': 'achievement_focus_master_${i}_title',
        'descKey': 'achievement_focus_master_${i}_desc',
        'icon': '🍅',
        'target': [10, 50, 200, 500][i],
      },
    // 持续耕耘
    for (var i = 0; i < 3; i++)
      {
        'achievementId': 'persistence_$i',
        'type': 'persistence',
        'titleKey': 'achievement_persistence_${i}_title',
        'descKey': 'achievement_persistence_${i}_desc',
        'icon': '🔥',
        'target': [7, 30, 100][i],
      },
    // 链路大师（动态判定，target=1）
    {
      'achievementId': 'chain_master_0',
      'type': 'chain_master',
      'titleKey': 'achievement_chain_master_0_title',
      'descKey': 'achievement_chain_master_0_desc',
      'icon': '🔗',
      'target': 1,
    },
  ];
}
