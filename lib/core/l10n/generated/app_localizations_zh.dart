// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'MySkillTree 技能熔炉';

  @override
  String get appSlogan => '规划 · 执行 · 记录 · 反馈';

  @override
  String get tabSkillTree => '技能树';

  @override
  String get tabFocus => '专注';

  @override
  String get tabTodo => '待办';

  @override
  String get tabDashboard => '仪表盘';

  @override
  String get tabAchievements => '成就';

  @override
  String get tabProfile => '我的';

  @override
  String get settings => '设置';

  @override
  String get todoEmpty => '暂无待办，点击 + 添加';

  @override
  String get todoAdd => '新增待办';

  @override
  String get todoEdit => '编辑待办';

  @override
  String get todoName => '待办名';

  @override
  String get todoContent => '待办内容';

  @override
  String get todoSetDate => '设置目标时间（可选）';

  @override
  String get todoRemain => '还剩';

  @override
  String get todoOverdue => '已过期';

  @override
  String get todoDays => '天';

  @override
  String get todoDeleteConfirm => '删除待办';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确认';

  @override
  String get next => '下一步';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get edit => '编辑';

  @override
  String get add => '添加';

  @override
  String get close => '关闭';

  @override
  String get retry => '重试';

  @override
  String get ok => '好的';

  @override
  String get back => '返回';

  @override
  String get search => '搜索';

  @override
  String get loading => '加载中...';

  @override
  String get empty => '暂无数据';

  @override
  String get saved => '已保存';

  @override
  String get done => '完成';

  @override
  String get skillHumanTree => '人类知识库';

  @override
  String get skillMyTree => '我的技能';

  @override
  String get skillHideUnlit => '隐藏未点亮';

  @override
  String get skillImport => '导入';

  @override
  String get skillExport => '导出';

  @override
  String get skillAiGenerate => 'AI生成';

  @override
  String get skillAddRoot => '新建大类';

  @override
  String get skillAddChild => '添加子节点';

  @override
  String get skillRate => '定级';

  @override
  String get skillRename => '重命名';

  @override
  String get skillNotRated => '未定级';

  @override
  String get skillAware => '了解';

  @override
  String get skillFamiliar => '熟悉';

  @override
  String get skillProficient => '熟练';

  @override
  String get skillExpert => '精通';

  @override
  String get skillTestBased => '测试定级';

  @override
  String get skillManualBased => '手动定级';

  @override
  String get skillBorrow => '借用到个人树';

  @override
  String get skillBorrowed => '已借用';

  @override
  String get skillInProgress => '进行中';

  @override
  String get skillMastered => '已掌握';

  @override
  String get skillNodeName => '技能名称';

  @override
  String get skillNodeIcon => '图标';

  @override
  String get skillNodeColor => '节点颜色';

  @override
  String get skillClearIcon => '清除图标';

  @override
  String get skillIconOptional => '图标（可选）';

  @override
  String get skillHideIcon => '不设置图标';

  @override
  String get skillNodeDesc => '描述';

  @override
  String get skillCategory => '分类';

  @override
  String get skillDescription => '技能说明';

  @override
  String get skillStudyAdvice => '学习建议';

  @override
  String get skillEditInfo => '编辑说明 / 建议';

  @override
  String get skillDescHint => '这段技能是什么、包含哪些知识（支持链接 [文字](https://...)）';

  @override
  String get skillAdviceHint => '如何学习：步骤、资源、练习方法（支持链接 [文字](https://...)）';

  @override
  String get skillLinkHint => '💡 支持 Markdown 链接 [文字](url)，也可直接粘贴网址，点击可打开浏览器';

  @override
  String get skillInfoSaved => '已保存说明与建议 ✅';

  @override
  String get skillRenameCategory => '重命名大类';

  @override
  String get skillDeleteCategoryDesc => '删除该大类会连同其下所有技能一起删除，且无法恢复。';

  @override
  String get skillCount => '个技能';

  @override
  String get skillLevel => '等级';

  @override
  String get skillDeleteConfirmTitle => '删除该技能？';

  @override
  String get skillDeleteConfirmDesc => '删除后将无法恢复，其子节点也会一并删除。';

  @override
  String get skillNoChildren => '暂无子技能，点击 + 添加';

  @override
  String get skillLongPressHint => '长按节点可定级 / 编辑 / 删除';

  @override
  String get skillTreeEmpty => '个人技能树还是空的\n点击右下角 + 开始创建，或从人类知识库借用';

  @override
  String get skillRateTitle => '技能点亮';

  @override
  String get skillRateHint => '选择掌握程度，点亮此技能';

  @override
  String get skillUnlitHint => '未点亮，暂不展示在学习统计中';

  @override
  String get skillLit => '已点亮';

  @override
  String get skillLitHint => '已计入学习统计，点击可取消点亮';

  @override
  String get skillUnlit => '未点亮';

  @override
  String get skillAiGenerateTitle => 'AI 生成技能树';

  @override
  String get skillAiGenerateHint => '例如：我想成为独立游戏开发者，需要学习哪些技能？';

  @override
  String get skillAiGenerateBtn => '生成';

  @override
  String get skillAiGenerating => '正在生成技能树...';

  @override
  String get skillAiFailed => 'AI 返回异常，请重试或检查配置';

  @override
  String get skillAiParsed => 'AI 已生成，可编辑后保存';

  @override
  String get skillAiSaveTitle => '保存生成的技能树？';

  @override
  String get skillAiNeedKey => '请先在设置中填写 API Key';

  @override
  String get skillSortMode => '排序模式（点选 2 个同级节点）';

  @override
  String get skillSortDone => '完成排序';

  @override
  String get skillShowSkeleton => '展示骨架';

  @override
  String get skillSkeletonHint => '骨架视图：展示所有大类与已点亮技能（含连接路径）';

  @override
  String get pomoFocus => '专注中';

  @override
  String get pomoBreak => '休息中';

  @override
  String get pomoReady => '准备开始';

  @override
  String get pomoStart => '开始';

  @override
  String get pomoPause => '暂停';

  @override
  String get pomoResume => '继续';

  @override
  String get pomoReset => '重置';

  @override
  String get pomoAbandon => '放弃';

  @override
  String get pomoFocusingMsg => '专注中，加油！';

  @override
  String get pomoBreakMsg => '休息一下～';

  @override
  String get pomoReadyMsg => '准备就绪';

  @override
  String get pomoSelectSkill => '选择关联技能';

  @override
  String get pomoSelectSkillHint => '请选择一个「进行中」的个人技能';

  @override
  String get pomoNoSkill => '没有进行中的技能，请先在技能树中创建或借用一个技能';

  @override
  String get pomoFocusDuration => '专注时长';

  @override
  String get pomoBreakDuration => '休息时长';

  @override
  String get pomoFocusDone => '专注完成，休息一下吧 🎉';

  @override
  String get pomoBreakDone => '休息结束，继续加油！';

  @override
  String get pomoAbandonTitle => '放弃本次专注？';

  @override
  String get pomoAbandonDesc => '本次将记录为一次打断';

  @override
  String get pomoStop => '中止';

  @override
  String get pomoStopTitle => '中止本次专注？';

  @override
  String get pomoStopDesc => '将记录您已专注的时长，并计入总学习时间';

  @override
  String get pomoStoppedRecorded => '已记录专注';

  @override
  String get pomoManualAdd => '手动补录';

  @override
  String get pomoManualAddHint => '学习时没带手机？在这里补录本次学习时长';

  @override
  String get pomoMinutes => '分钟';

  @override
  String get pomoCompletedRecorded => '已记录本次专注';

  @override
  String get pomoGoToSkillTree => '去技能树';

  @override
  String get pomoSkipSkill => '不绑定技能';

  @override
  String get pomoSkipSkillHint => '专注时间只计入用户总时长';

  @override
  String get pomoCustom => '自定义';

  @override
  String get pomoStartWithoutSkill => '当前未绑定技能，专注时间将只计入您的总时长，继续吗？';

  @override
  String get pomoPickSkill => '选择技能';

  @override
  String get pomoUnbound => '未绑定技能';

  @override
  String get filterAll => '全部';

  @override
  String get filterInProgress => '进行中';

  @override
  String get filterLit => '已点亮';

  @override
  String get setAbout => '关于';

  @override
  String get setVersion => '版本更新';

  @override
  String get dashTitle => '成长仪表盘';

  @override
  String get dashMonthTotal => '本月学习';

  @override
  String get dashMonthLit => '点亮技能';

  @override
  String get dashMonthPomo => '完成番茄钟';

  @override
  String get dashNoChange => '这一天没有技能变化，去学点什么吧 🌱';

  @override
  String get dashSkillLog => '技能日志';

  @override
  String get dashToday => '今日';

  @override
  String get dashMinutes => '分钟';

  @override
  String get dashStreak => '连续学习';

  @override
  String get dashStreakDays => '天';

  @override
  String get dashHeatmapLegend => '少 → 多';

  @override
  String get achTitle => '成就殿堂';

  @override
  String get achUnlockedAll => '全部已解锁';

  @override
  String get achUnlocked => '已解锁';

  @override
  String get achLocked => '未解锁';

  @override
  String get achCongrats => '恭喜解锁';

  @override
  String get achShare => '分享成就';

  @override
  String get achProgress => '进度';

  @override
  String get achEmpty => '暂无自定义成就';

  @override
  String get achCreateCustom => '创建自定义成就';

  @override
  String get achCustomName => '成就名称';

  @override
  String get achCustomIcon => '图标 (emoji)';

  @override
  String get achCustomDesc => '达成条件描述';

  @override
  String get achAchieved => '已达成';

  @override
  String get achTapToDetail => '点击查看详情';

  @override
  String get achUnlockAt => '解锁于';

  @override
  String get achLitMaster => '点亮狂人';

  @override
  String get achFocusMaster => '专注大师';

  @override
  String get achChainMaster => '链路大师';

  @override
  String get achPersistence => '持续耕耘';

  @override
  String get achCustom => '自定义';

  @override
  String get profileNickname => '昵称';

  @override
  String get profileBio => '个人简介';

  @override
  String get profileBioHint => '一句话介绍自己';

  @override
  String get profileGoal => '长期目标';

  @override
  String get profileGoalHint => '例如：成为一名全栈工程师';

  @override
  String get profileRadar => '五维属性';

  @override
  String get profileAiAnalysis => 'AI深度分析';

  @override
  String get profileAiEnhanced => 'AI增强';

  @override
  String get profileFormula => '公式计算';

  @override
  String get profileViewDetails => '查看属性明细';

  @override
  String get profileEdit => '编辑资料';

  @override
  String get profileRadarSourceLocal => '本地公式计算';

  @override
  String get profileRadarSourceAi => 'AI 深度分析';

  @override
  String get profileAiComment => 'AI 评语';

  @override
  String get profileAiAnalyzing => 'AI 正在分析你的技能树...';

  @override
  String get profileAiNeedKey => '请先在设置中填写 API Key';

  @override
  String get profileAiNeedLit => '请先点亮至少一个技能节点';

  @override
  String get profileAiAnalysisDone => 'AI 分析完成';

  @override
  String get profileRadarLogic => '逻辑';

  @override
  String get profileRadarCreativity => '创造';

  @override
  String get profileRadarExecution => '执行';

  @override
  String get profileRadarCommunication => '沟通';

  @override
  String get profileRadarFocus => '专注';

  @override
  String profileLevelSummary(Object count) {
    return '已点亮 $count 个技能';
  }

  @override
  String profilePomodoroSummary(Object count) {
    return '累计完成 $count 个番茄钟';
  }

  @override
  String get setLanguage => '语言';

  @override
  String get setTheme => '主题';

  @override
  String get setAiConfig => 'AI 配置';

  @override
  String get setApiKey => 'API Key';

  @override
  String get setBaseUrl => '接口地址';

  @override
  String get setModel => '模型';

  @override
  String get setNotification => '通知提醒';

  @override
  String get setKeepScreenOn => '专注时保持亮屏';

  @override
  String get setDbSize => '数据库大小';

  @override
  String get setExportAll => '导出全部数据';

  @override
  String get setImportData => '导入数据';

  @override
  String get setLangZh => '简体中文';

  @override
  String get setLangEn => 'English';

  @override
  String get setThemeSystem => '跟随系统';

  @override
  String get setThemeLight => '浅色';

  @override
  String get setThemeDark => '深色';

  @override
  String get setAiHint => '支持 OpenAI 及兼容接口（如 DeepSeek），留空使用默认值';

  @override
  String get setBaseUrlHint => 'https://api.openai.com/v1';

  @override
  String get setModelHint => 'gpt-3.5-turbo / deepseek-chat';

  @override
  String get setApiKeyHint => 'sk-...';

  @override
  String get setExportSuccess => '数据已导出';

  @override
  String get setImportSuccess => '导入成功';

  @override
  String get setImportFail => '导入失败，文件格式不正确';

  @override
  String get setExportFail => '导出失败';

  @override
  String get setConfirmImport => '导入将覆盖当前数据，确定继续？';

  @override
  String get setNeedNetwork => '需要网络连接';

  @override
  String get setPreviewMode => '预览模式：数据库不可用（当前平台仅作界面预览）';

  @override
  String get achievementLitMaster0Title => '初露锋芒';

  @override
  String get achievementLitMaster0Desc => '点亮 5 个叶子技能';

  @override
  String get achievementLitMaster1Title => '小有所成';

  @override
  String get achievementLitMaster1Desc => '点亮 10 个叶子技能';

  @override
  String get achievementLitMaster2Title => '百炼成钢';

  @override
  String get achievementLitMaster2Desc => '点亮 50 个叶子技能';

  @override
  String get achievementLitMaster3Title => '技能收藏家';

  @override
  String get achievementLitMaster3Desc => '点亮 100 个叶子技能';

  @override
  String get achievementFocusMaster0Title => '初尝专注';

  @override
  String get achievementFocusMaster0Desc => '完成 10 个番茄钟';

  @override
  String get achievementFocusMaster1Title => '专注践行者';

  @override
  String get achievementFocusMaster1Desc => '完成 50 个番茄钟';

  @override
  String get achievementFocusMaster2Title => '专注大师';

  @override
  String get achievementFocusMaster2Desc => '完成 200 个番茄钟';

  @override
  String get achievementFocusMaster3Title => '专注宗师';

  @override
  String get achievementFocusMaster3Desc => '完成 500 个番茄钟';

  @override
  String get achievementPersistence0Title => '坚持一周';

  @override
  String get achievementPersistence0Desc => '连续学习 7 天';

  @override
  String get achievementPersistence1Title => '月度坚持';

  @override
  String get achievementPersistence1Desc => '连续学习 30 天';

  @override
  String get achievementPersistence2Title => '百日坚持';

  @override
  String get achievementPersistence2Desc => '连续学习 100 天';

  @override
  String get achievementChainMaster0Title => '链路大师';

  @override
  String get achievementChainMaster0Desc => '完整点亮一条依赖链';
}
