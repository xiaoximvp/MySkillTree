import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In zh, this message translates to:
  /// **'MySkillTree 技能熔炉'**
  String get appTitle;

  /// No description provided for @appSlogan.
  ///
  /// In zh, this message translates to:
  /// **'规划 · 执行 · 记录 · 反馈'**
  String get appSlogan;

  /// No description provided for @tabSkillTree.
  ///
  /// In zh, this message translates to:
  /// **'技能树'**
  String get tabSkillTree;

  /// No description provided for @tabFocus.
  ///
  /// In zh, this message translates to:
  /// **'专注'**
  String get tabFocus;

  /// No description provided for @tabTodo.
  ///
  /// In zh, this message translates to:
  /// **'待办'**
  String get tabTodo;

  /// No description provided for @tabDashboard.
  ///
  /// In zh, this message translates to:
  /// **'仪表盘'**
  String get tabDashboard;

  /// No description provided for @tabAchievements.
  ///
  /// In zh, this message translates to:
  /// **'成就'**
  String get tabAchievements;

  /// No description provided for @tabProfile.
  ///
  /// In zh, this message translates to:
  /// **'我的'**
  String get tabProfile;

  /// No description provided for @settings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settings;

  /// No description provided for @todoEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无待办，点击 + 添加'**
  String get todoEmpty;

  /// No description provided for @todoAdd.
  ///
  /// In zh, this message translates to:
  /// **'新增待办'**
  String get todoAdd;

  /// No description provided for @todoEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑待办'**
  String get todoEdit;

  /// No description provided for @todoName.
  ///
  /// In zh, this message translates to:
  /// **'待办名'**
  String get todoName;

  /// No description provided for @todoContent.
  ///
  /// In zh, this message translates to:
  /// **'待办内容'**
  String get todoContent;

  /// No description provided for @todoSetDate.
  ///
  /// In zh, this message translates to:
  /// **'设置目标时间（可选）'**
  String get todoSetDate;

  /// No description provided for @todoRemain.
  ///
  /// In zh, this message translates to:
  /// **'还剩'**
  String get todoRemain;

  /// No description provided for @todoOverdue.
  ///
  /// In zh, this message translates to:
  /// **'已过期'**
  String get todoOverdue;

  /// No description provided for @todoDays.
  ///
  /// In zh, this message translates to:
  /// **'天'**
  String get todoDays;

  /// No description provided for @todoDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除待办'**
  String get todoDeleteConfirm;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get confirm;

  /// No description provided for @next.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get next;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In zh, this message translates to:
  /// **'编辑'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get add;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retry;

  /// No description provided for @ok.
  ///
  /// In zh, this message translates to:
  /// **'好的'**
  String get ok;

  /// No description provided for @back.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get back;

  /// No description provided for @search.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get search;

  /// No description provided for @loading.
  ///
  /// In zh, this message translates to:
  /// **'加载中...'**
  String get loading;

  /// No description provided for @empty.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get empty;

  /// No description provided for @saved.
  ///
  /// In zh, this message translates to:
  /// **'已保存'**
  String get saved;

  /// No description provided for @done.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get done;

  /// No description provided for @skillHumanTree.
  ///
  /// In zh, this message translates to:
  /// **'人类知识库'**
  String get skillHumanTree;

  /// No description provided for @skillMyTree.
  ///
  /// In zh, this message translates to:
  /// **'我的技能'**
  String get skillMyTree;

  /// No description provided for @skillHideUnlit.
  ///
  /// In zh, this message translates to:
  /// **'隐藏未点亮'**
  String get skillHideUnlit;

  /// No description provided for @skillImport.
  ///
  /// In zh, this message translates to:
  /// **'导入'**
  String get skillImport;

  /// No description provided for @skillExport.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get skillExport;

  /// No description provided for @skillAiGenerate.
  ///
  /// In zh, this message translates to:
  /// **'AI生成'**
  String get skillAiGenerate;

  /// No description provided for @skillAddRoot.
  ///
  /// In zh, this message translates to:
  /// **'新建大类'**
  String get skillAddRoot;

  /// No description provided for @skillAddChild.
  ///
  /// In zh, this message translates to:
  /// **'添加子节点'**
  String get skillAddChild;

  /// No description provided for @skillRate.
  ///
  /// In zh, this message translates to:
  /// **'定级'**
  String get skillRate;

  /// No description provided for @skillRename.
  ///
  /// In zh, this message translates to:
  /// **'重命名'**
  String get skillRename;

  /// No description provided for @skillNotRated.
  ///
  /// In zh, this message translates to:
  /// **'未定级'**
  String get skillNotRated;

  /// No description provided for @skillAware.
  ///
  /// In zh, this message translates to:
  /// **'了解'**
  String get skillAware;

  /// No description provided for @skillFamiliar.
  ///
  /// In zh, this message translates to:
  /// **'熟悉'**
  String get skillFamiliar;

  /// No description provided for @skillProficient.
  ///
  /// In zh, this message translates to:
  /// **'熟练'**
  String get skillProficient;

  /// No description provided for @skillExpert.
  ///
  /// In zh, this message translates to:
  /// **'精通'**
  String get skillExpert;

  /// No description provided for @skillTestBased.
  ///
  /// In zh, this message translates to:
  /// **'测试定级'**
  String get skillTestBased;

  /// No description provided for @skillManualBased.
  ///
  /// In zh, this message translates to:
  /// **'手动定级'**
  String get skillManualBased;

  /// No description provided for @skillBorrow.
  ///
  /// In zh, this message translates to:
  /// **'借用到个人树'**
  String get skillBorrow;

  /// No description provided for @skillBorrowed.
  ///
  /// In zh, this message translates to:
  /// **'已借用'**
  String get skillBorrowed;

  /// No description provided for @skillInProgress.
  ///
  /// In zh, this message translates to:
  /// **'进行中'**
  String get skillInProgress;

  /// No description provided for @skillMastered.
  ///
  /// In zh, this message translates to:
  /// **'已掌握'**
  String get skillMastered;

  /// No description provided for @skillNodeName.
  ///
  /// In zh, this message translates to:
  /// **'技能名称'**
  String get skillNodeName;

  /// No description provided for @skillNodeIcon.
  ///
  /// In zh, this message translates to:
  /// **'图标'**
  String get skillNodeIcon;

  /// No description provided for @skillNodeColor.
  ///
  /// In zh, this message translates to:
  /// **'节点颜色'**
  String get skillNodeColor;

  /// No description provided for @skillClearIcon.
  ///
  /// In zh, this message translates to:
  /// **'清除图标'**
  String get skillClearIcon;

  /// No description provided for @skillIconOptional.
  ///
  /// In zh, this message translates to:
  /// **'图标（可选）'**
  String get skillIconOptional;

  /// No description provided for @skillHideIcon.
  ///
  /// In zh, this message translates to:
  /// **'不设置图标'**
  String get skillHideIcon;

  /// No description provided for @skillNodeDesc.
  ///
  /// In zh, this message translates to:
  /// **'描述'**
  String get skillNodeDesc;

  /// No description provided for @skillCategory.
  ///
  /// In zh, this message translates to:
  /// **'分类'**
  String get skillCategory;

  /// No description provided for @skillDescription.
  ///
  /// In zh, this message translates to:
  /// **'技能说明'**
  String get skillDescription;

  /// No description provided for @skillStudyAdvice.
  ///
  /// In zh, this message translates to:
  /// **'学习建议'**
  String get skillStudyAdvice;

  /// No description provided for @skillEditInfo.
  ///
  /// In zh, this message translates to:
  /// **'编辑说明 / 建议'**
  String get skillEditInfo;

  /// No description provided for @skillDescHint.
  ///
  /// In zh, this message translates to:
  /// **'这段技能是什么、包含哪些知识（支持链接 [文字](https://...)）'**
  String get skillDescHint;

  /// No description provided for @skillAdviceHint.
  ///
  /// In zh, this message translates to:
  /// **'如何学习：步骤、资源、练习方法（支持链接 [文字](https://...)）'**
  String get skillAdviceHint;

  /// No description provided for @skillLinkHint.
  ///
  /// In zh, this message translates to:
  /// **'💡 支持 Markdown 链接 [文字](url)，也可直接粘贴网址，点击可打开浏览器'**
  String get skillLinkHint;

  /// No description provided for @skillInfoSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存说明与建议 ✅'**
  String get skillInfoSaved;

  /// No description provided for @skillRenameCategory.
  ///
  /// In zh, this message translates to:
  /// **'重命名大类'**
  String get skillRenameCategory;

  /// No description provided for @skillDeleteCategoryDesc.
  ///
  /// In zh, this message translates to:
  /// **'删除该大类会连同其下所有技能一起删除，且无法恢复。'**
  String get skillDeleteCategoryDesc;

  /// No description provided for @skillCount.
  ///
  /// In zh, this message translates to:
  /// **'个技能'**
  String get skillCount;

  /// No description provided for @skillLevel.
  ///
  /// In zh, this message translates to:
  /// **'等级'**
  String get skillLevel;

  /// No description provided for @skillDeleteConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除该技能？'**
  String get skillDeleteConfirmTitle;

  /// No description provided for @skillDeleteConfirmDesc.
  ///
  /// In zh, this message translates to:
  /// **'删除后将无法恢复，其子节点也会一并删除。'**
  String get skillDeleteConfirmDesc;

  /// No description provided for @skillNoChildren.
  ///
  /// In zh, this message translates to:
  /// **'暂无子技能，点击 + 添加'**
  String get skillNoChildren;

  /// No description provided for @skillLongPressHint.
  ///
  /// In zh, this message translates to:
  /// **'长按节点可定级 / 编辑 / 删除'**
  String get skillLongPressHint;

  /// No description provided for @skillTreeEmpty.
  ///
  /// In zh, this message translates to:
  /// **'个人技能树还是空的\n点击右下角 + 开始创建，或从人类知识库借用'**
  String get skillTreeEmpty;

  /// No description provided for @skillRateTitle.
  ///
  /// In zh, this message translates to:
  /// **'技能点亮'**
  String get skillRateTitle;

  /// No description provided for @skillRateHint.
  ///
  /// In zh, this message translates to:
  /// **'选择掌握程度，点亮此技能'**
  String get skillRateHint;

  /// No description provided for @skillUnlitHint.
  ///
  /// In zh, this message translates to:
  /// **'未点亮，暂不展示在学习统计中'**
  String get skillUnlitHint;

  /// No description provided for @skillLit.
  ///
  /// In zh, this message translates to:
  /// **'已点亮'**
  String get skillLit;

  /// No description provided for @skillLitHint.
  ///
  /// In zh, this message translates to:
  /// **'已计入学习统计，点击可取消点亮'**
  String get skillLitHint;

  /// No description provided for @skillUnlit.
  ///
  /// In zh, this message translates to:
  /// **'未点亮'**
  String get skillUnlit;

  /// No description provided for @skillAiGenerateTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI 生成技能树'**
  String get skillAiGenerateTitle;

  /// No description provided for @skillAiGenerateHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：我想成为独立游戏开发者，需要学习哪些技能？'**
  String get skillAiGenerateHint;

  /// No description provided for @skillAiGenerateBtn.
  ///
  /// In zh, this message translates to:
  /// **'生成'**
  String get skillAiGenerateBtn;

  /// No description provided for @skillAiGenerating.
  ///
  /// In zh, this message translates to:
  /// **'正在生成技能树...'**
  String get skillAiGenerating;

  /// No description provided for @skillAiFailed.
  ///
  /// In zh, this message translates to:
  /// **'AI 返回异常，请重试或检查配置'**
  String get skillAiFailed;

  /// No description provided for @skillAiParsed.
  ///
  /// In zh, this message translates to:
  /// **'AI 已生成，可编辑后保存'**
  String get skillAiParsed;

  /// No description provided for @skillAiSaveTitle.
  ///
  /// In zh, this message translates to:
  /// **'保存生成的技能树？'**
  String get skillAiSaveTitle;

  /// No description provided for @skillAiNeedKey.
  ///
  /// In zh, this message translates to:
  /// **'请先在设置中填写 API Key'**
  String get skillAiNeedKey;

  /// No description provided for @skillSortMode.
  ///
  /// In zh, this message translates to:
  /// **'排序模式（点选 2 个同级节点）'**
  String get skillSortMode;

  /// No description provided for @skillSortDone.
  ///
  /// In zh, this message translates to:
  /// **'完成排序'**
  String get skillSortDone;

  /// No description provided for @skillShowSkeleton.
  ///
  /// In zh, this message translates to:
  /// **'展示骨架'**
  String get skillShowSkeleton;

  /// No description provided for @skillSkeletonHint.
  ///
  /// In zh, this message translates to:
  /// **'骨架视图：展示所有大类与已点亮技能（含连接路径）'**
  String get skillSkeletonHint;

  /// No description provided for @pomoFocus.
  ///
  /// In zh, this message translates to:
  /// **'专注中'**
  String get pomoFocus;

  /// No description provided for @pomoBreak.
  ///
  /// In zh, this message translates to:
  /// **'休息中'**
  String get pomoBreak;

  /// No description provided for @pomoReady.
  ///
  /// In zh, this message translates to:
  /// **'准备开始'**
  String get pomoReady;

  /// No description provided for @pomoStart.
  ///
  /// In zh, this message translates to:
  /// **'开始'**
  String get pomoStart;

  /// No description provided for @pomoPause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get pomoPause;

  /// No description provided for @pomoResume.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get pomoResume;

  /// No description provided for @pomoReset.
  ///
  /// In zh, this message translates to:
  /// **'重置'**
  String get pomoReset;

  /// No description provided for @pomoAbandon.
  ///
  /// In zh, this message translates to:
  /// **'放弃'**
  String get pomoAbandon;

  /// No description provided for @pomoFocusingMsg.
  ///
  /// In zh, this message translates to:
  /// **'专注中，加油！'**
  String get pomoFocusingMsg;

  /// No description provided for @pomoBreakMsg.
  ///
  /// In zh, this message translates to:
  /// **'休息一下～'**
  String get pomoBreakMsg;

  /// No description provided for @pomoReadyMsg.
  ///
  /// In zh, this message translates to:
  /// **'准备就绪'**
  String get pomoReadyMsg;

  /// No description provided for @pomoSelectSkill.
  ///
  /// In zh, this message translates to:
  /// **'选择关联技能'**
  String get pomoSelectSkill;

  /// No description provided for @pomoSelectSkillHint.
  ///
  /// In zh, this message translates to:
  /// **'请选择一个「进行中」的个人技能'**
  String get pomoSelectSkillHint;

  /// No description provided for @pomoNoSkill.
  ///
  /// In zh, this message translates to:
  /// **'没有进行中的技能，请先在技能树中创建或借用一个技能'**
  String get pomoNoSkill;

  /// No description provided for @pomoFocusDuration.
  ///
  /// In zh, this message translates to:
  /// **'专注时长'**
  String get pomoFocusDuration;

  /// No description provided for @pomoBreakDuration.
  ///
  /// In zh, this message translates to:
  /// **'休息时长'**
  String get pomoBreakDuration;

  /// No description provided for @pomoFocusDone.
  ///
  /// In zh, this message translates to:
  /// **'专注完成，休息一下吧 🎉'**
  String get pomoFocusDone;

  /// No description provided for @pomoBreakDone.
  ///
  /// In zh, this message translates to:
  /// **'休息结束，继续加油！'**
  String get pomoBreakDone;

  /// No description provided for @pomoAbandonTitle.
  ///
  /// In zh, this message translates to:
  /// **'放弃本次专注？'**
  String get pomoAbandonTitle;

  /// No description provided for @pomoAbandonDesc.
  ///
  /// In zh, this message translates to:
  /// **'本次将记录为一次打断'**
  String get pomoAbandonDesc;

  /// No description provided for @pomoStop.
  ///
  /// In zh, this message translates to:
  /// **'中止'**
  String get pomoStop;

  /// No description provided for @pomoStopTitle.
  ///
  /// In zh, this message translates to:
  /// **'中止本次专注？'**
  String get pomoStopTitle;

  /// No description provided for @pomoStopDesc.
  ///
  /// In zh, this message translates to:
  /// **'将记录您已专注的时长，并计入总学习时间'**
  String get pomoStopDesc;

  /// No description provided for @pomoStoppedRecorded.
  ///
  /// In zh, this message translates to:
  /// **'已记录专注'**
  String get pomoStoppedRecorded;

  /// No description provided for @pomoManualAdd.
  ///
  /// In zh, this message translates to:
  /// **'手动补录'**
  String get pomoManualAdd;

  /// No description provided for @pomoManualAddHint.
  ///
  /// In zh, this message translates to:
  /// **'学习时没带手机？在这里补录本次学习时长'**
  String get pomoManualAddHint;

  /// No description provided for @pomoMinutes.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get pomoMinutes;

  /// No description provided for @pomoCompletedRecorded.
  ///
  /// In zh, this message translates to:
  /// **'已记录本次专注'**
  String get pomoCompletedRecorded;

  /// No description provided for @pomoGoToSkillTree.
  ///
  /// In zh, this message translates to:
  /// **'去技能树'**
  String get pomoGoToSkillTree;

  /// No description provided for @pomoSkipSkill.
  ///
  /// In zh, this message translates to:
  /// **'不绑定技能'**
  String get pomoSkipSkill;

  /// No description provided for @pomoSkipSkillHint.
  ///
  /// In zh, this message translates to:
  /// **'专注时间只计入用户总时长'**
  String get pomoSkipSkillHint;

  /// No description provided for @pomoCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get pomoCustom;

  /// No description provided for @pomoStartWithoutSkill.
  ///
  /// In zh, this message translates to:
  /// **'当前未绑定技能，专注时间将只计入您的总时长，继续吗？'**
  String get pomoStartWithoutSkill;

  /// No description provided for @pomoPickSkill.
  ///
  /// In zh, this message translates to:
  /// **'选择技能'**
  String get pomoPickSkill;

  /// No description provided for @pomoUnbound.
  ///
  /// In zh, this message translates to:
  /// **'未绑定技能'**
  String get pomoUnbound;

  /// No description provided for @filterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get filterAll;

  /// No description provided for @filterInProgress.
  ///
  /// In zh, this message translates to:
  /// **'进行中'**
  String get filterInProgress;

  /// No description provided for @filterLit.
  ///
  /// In zh, this message translates to:
  /// **'已点亮'**
  String get filterLit;

  /// No description provided for @setAbout.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get setAbout;

  /// No description provided for @setVersion.
  ///
  /// In zh, this message translates to:
  /// **'版本更新'**
  String get setVersion;

  /// No description provided for @dashTitle.
  ///
  /// In zh, this message translates to:
  /// **'成长仪表盘'**
  String get dashTitle;

  /// No description provided for @dashMonthTotal.
  ///
  /// In zh, this message translates to:
  /// **'本月学习'**
  String get dashMonthTotal;

  /// No description provided for @dashMonthLit.
  ///
  /// In zh, this message translates to:
  /// **'点亮技能'**
  String get dashMonthLit;

  /// No description provided for @dashMonthPomo.
  ///
  /// In zh, this message translates to:
  /// **'完成番茄钟'**
  String get dashMonthPomo;

  /// No description provided for @dashNoChange.
  ///
  /// In zh, this message translates to:
  /// **'这一天没有技能变化，去学点什么吧 🌱'**
  String get dashNoChange;

  /// No description provided for @dashSkillLog.
  ///
  /// In zh, this message translates to:
  /// **'技能日志'**
  String get dashSkillLog;

  /// No description provided for @dashToday.
  ///
  /// In zh, this message translates to:
  /// **'今日'**
  String get dashToday;

  /// No description provided for @dashMinutes.
  ///
  /// In zh, this message translates to:
  /// **'分钟'**
  String get dashMinutes;

  /// No description provided for @dashStreak.
  ///
  /// In zh, this message translates to:
  /// **'连续学习'**
  String get dashStreak;

  /// No description provided for @dashStreakDays.
  ///
  /// In zh, this message translates to:
  /// **'天'**
  String get dashStreakDays;

  /// No description provided for @dashHeatmapLegend.
  ///
  /// In zh, this message translates to:
  /// **'少 → 多'**
  String get dashHeatmapLegend;

  /// No description provided for @achTitle.
  ///
  /// In zh, this message translates to:
  /// **'成就殿堂'**
  String get achTitle;

  /// No description provided for @achUnlockedAll.
  ///
  /// In zh, this message translates to:
  /// **'全部已解锁'**
  String get achUnlockedAll;

  /// No description provided for @achUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'已解锁'**
  String get achUnlocked;

  /// No description provided for @achLocked.
  ///
  /// In zh, this message translates to:
  /// **'未解锁'**
  String get achLocked;

  /// No description provided for @achCongrats.
  ///
  /// In zh, this message translates to:
  /// **'恭喜解锁'**
  String get achCongrats;

  /// No description provided for @achShare.
  ///
  /// In zh, this message translates to:
  /// **'分享成就'**
  String get achShare;

  /// No description provided for @achProgress.
  ///
  /// In zh, this message translates to:
  /// **'进度'**
  String get achProgress;

  /// No description provided for @achEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无自定义成就'**
  String get achEmpty;

  /// No description provided for @achCreateCustom.
  ///
  /// In zh, this message translates to:
  /// **'创建自定义成就'**
  String get achCreateCustom;

  /// No description provided for @achCustomName.
  ///
  /// In zh, this message translates to:
  /// **'成就名称'**
  String get achCustomName;

  /// No description provided for @achCustomIcon.
  ///
  /// In zh, this message translates to:
  /// **'图标 (emoji)'**
  String get achCustomIcon;

  /// No description provided for @achCustomDesc.
  ///
  /// In zh, this message translates to:
  /// **'达成条件描述'**
  String get achCustomDesc;

  /// No description provided for @achAchieved.
  ///
  /// In zh, this message translates to:
  /// **'已达成'**
  String get achAchieved;

  /// No description provided for @achTapToDetail.
  ///
  /// In zh, this message translates to:
  /// **'点击查看详情'**
  String get achTapToDetail;

  /// No description provided for @achUnlockAt.
  ///
  /// In zh, this message translates to:
  /// **'解锁于'**
  String get achUnlockAt;

  /// No description provided for @achLitMaster.
  ///
  /// In zh, this message translates to:
  /// **'点亮狂人'**
  String get achLitMaster;

  /// No description provided for @achFocusMaster.
  ///
  /// In zh, this message translates to:
  /// **'专注大师'**
  String get achFocusMaster;

  /// No description provided for @achChainMaster.
  ///
  /// In zh, this message translates to:
  /// **'链路大师'**
  String get achChainMaster;

  /// No description provided for @achPersistence.
  ///
  /// In zh, this message translates to:
  /// **'持续耕耘'**
  String get achPersistence;

  /// No description provided for @achCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get achCustom;

  /// No description provided for @profileNickname.
  ///
  /// In zh, this message translates to:
  /// **'昵称'**
  String get profileNickname;

  /// No description provided for @profileBio.
  ///
  /// In zh, this message translates to:
  /// **'个人简介'**
  String get profileBio;

  /// No description provided for @profileBioHint.
  ///
  /// In zh, this message translates to:
  /// **'一句话介绍自己'**
  String get profileBioHint;

  /// No description provided for @profileGoal.
  ///
  /// In zh, this message translates to:
  /// **'长期目标'**
  String get profileGoal;

  /// No description provided for @profileGoalHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：成为一名全栈工程师'**
  String get profileGoalHint;

  /// No description provided for @profileRadar.
  ///
  /// In zh, this message translates to:
  /// **'五维属性'**
  String get profileRadar;

  /// No description provided for @profileAiAnalysis.
  ///
  /// In zh, this message translates to:
  /// **'AI深度分析'**
  String get profileAiAnalysis;

  /// No description provided for @profileAiEnhanced.
  ///
  /// In zh, this message translates to:
  /// **'AI增强'**
  String get profileAiEnhanced;

  /// No description provided for @profileFormula.
  ///
  /// In zh, this message translates to:
  /// **'公式计算'**
  String get profileFormula;

  /// No description provided for @profileViewDetails.
  ///
  /// In zh, this message translates to:
  /// **'查看属性明细'**
  String get profileViewDetails;

  /// No description provided for @profileEdit.
  ///
  /// In zh, this message translates to:
  /// **'编辑资料'**
  String get profileEdit;

  /// No description provided for @profileRadarSourceLocal.
  ///
  /// In zh, this message translates to:
  /// **'本地公式计算'**
  String get profileRadarSourceLocal;

  /// No description provided for @profileRadarSourceAi.
  ///
  /// In zh, this message translates to:
  /// **'AI 深度分析'**
  String get profileRadarSourceAi;

  /// No description provided for @profileAiComment.
  ///
  /// In zh, this message translates to:
  /// **'AI 评语'**
  String get profileAiComment;

  /// No description provided for @profileAiAnalyzing.
  ///
  /// In zh, this message translates to:
  /// **'AI 正在分析你的技能树...'**
  String get profileAiAnalyzing;

  /// No description provided for @profileAiNeedKey.
  ///
  /// In zh, this message translates to:
  /// **'请先在设置中填写 API Key'**
  String get profileAiNeedKey;

  /// No description provided for @profileAiNeedLit.
  ///
  /// In zh, this message translates to:
  /// **'请先点亮至少一个技能节点'**
  String get profileAiNeedLit;

  /// No description provided for @profileAiAnalysisDone.
  ///
  /// In zh, this message translates to:
  /// **'AI 分析完成'**
  String get profileAiAnalysisDone;

  /// No description provided for @profileRadarLogic.
  ///
  /// In zh, this message translates to:
  /// **'逻辑'**
  String get profileRadarLogic;

  /// No description provided for @profileRadarCreativity.
  ///
  /// In zh, this message translates to:
  /// **'创造'**
  String get profileRadarCreativity;

  /// No description provided for @profileRadarExecution.
  ///
  /// In zh, this message translates to:
  /// **'执行'**
  String get profileRadarExecution;

  /// No description provided for @profileRadarCommunication.
  ///
  /// In zh, this message translates to:
  /// **'沟通'**
  String get profileRadarCommunication;

  /// No description provided for @profileRadarFocus.
  ///
  /// In zh, this message translates to:
  /// **'专注'**
  String get profileRadarFocus;

  /// No description provided for @profileLevelSummary.
  ///
  /// In zh, this message translates to:
  /// **'已点亮 {count} 个技能'**
  String profileLevelSummary(Object count);

  /// No description provided for @profilePomodoroSummary.
  ///
  /// In zh, this message translates to:
  /// **'累计完成 {count} 个番茄钟'**
  String profilePomodoroSummary(Object count);

  /// No description provided for @setLanguage.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get setLanguage;

  /// No description provided for @setTheme.
  ///
  /// In zh, this message translates to:
  /// **'主题'**
  String get setTheme;

  /// No description provided for @setAiConfig.
  ///
  /// In zh, this message translates to:
  /// **'AI 配置'**
  String get setAiConfig;

  /// No description provided for @setApiKey.
  ///
  /// In zh, this message translates to:
  /// **'API Key'**
  String get setApiKey;

  /// No description provided for @setBaseUrl.
  ///
  /// In zh, this message translates to:
  /// **'接口地址'**
  String get setBaseUrl;

  /// No description provided for @setModel.
  ///
  /// In zh, this message translates to:
  /// **'模型'**
  String get setModel;

  /// No description provided for @setNotification.
  ///
  /// In zh, this message translates to:
  /// **'通知提醒'**
  String get setNotification;

  /// No description provided for @setKeepScreenOn.
  ///
  /// In zh, this message translates to:
  /// **'专注时保持亮屏'**
  String get setKeepScreenOn;

  /// No description provided for @setDbSize.
  ///
  /// In zh, this message translates to:
  /// **'数据库大小'**
  String get setDbSize;

  /// No description provided for @setExportAll.
  ///
  /// In zh, this message translates to:
  /// **'导出全部数据'**
  String get setExportAll;

  /// No description provided for @setImportData.
  ///
  /// In zh, this message translates to:
  /// **'导入数据'**
  String get setImportData;

  /// No description provided for @setLangZh.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get setLangZh;

  /// No description provided for @setLangEn.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get setLangEn;

  /// No description provided for @setThemeSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get setThemeSystem;

  /// No description provided for @setThemeLight.
  ///
  /// In zh, this message translates to:
  /// **'浅色'**
  String get setThemeLight;

  /// No description provided for @setThemeDark.
  ///
  /// In zh, this message translates to:
  /// **'深色'**
  String get setThemeDark;

  /// No description provided for @setAiHint.
  ///
  /// In zh, this message translates to:
  /// **'支持 OpenAI 及兼容接口（如 DeepSeek），留空使用默认值'**
  String get setAiHint;

  /// No description provided for @setBaseUrlHint.
  ///
  /// In zh, this message translates to:
  /// **'https://api.openai.com/v1'**
  String get setBaseUrlHint;

  /// No description provided for @setModelHint.
  ///
  /// In zh, this message translates to:
  /// **'gpt-3.5-turbo / deepseek-chat'**
  String get setModelHint;

  /// No description provided for @setApiKeyHint.
  ///
  /// In zh, this message translates to:
  /// **'sk-...'**
  String get setApiKeyHint;

  /// No description provided for @setExportSuccess.
  ///
  /// In zh, this message translates to:
  /// **'数据已导出'**
  String get setExportSuccess;

  /// No description provided for @setImportSuccess.
  ///
  /// In zh, this message translates to:
  /// **'导入成功'**
  String get setImportSuccess;

  /// No description provided for @setImportFail.
  ///
  /// In zh, this message translates to:
  /// **'导入失败，文件格式不正确'**
  String get setImportFail;

  /// No description provided for @setExportFail.
  ///
  /// In zh, this message translates to:
  /// **'导出失败'**
  String get setExportFail;

  /// No description provided for @setConfirmImport.
  ///
  /// In zh, this message translates to:
  /// **'导入将覆盖当前数据，确定继续？'**
  String get setConfirmImport;

  /// No description provided for @setNeedNetwork.
  ///
  /// In zh, this message translates to:
  /// **'需要网络连接'**
  String get setNeedNetwork;

  /// No description provided for @setPreviewMode.
  ///
  /// In zh, this message translates to:
  /// **'预览模式：数据库不可用（当前平台仅作界面预览）'**
  String get setPreviewMode;

  /// No description provided for @achievementLitMaster0Title.
  ///
  /// In zh, this message translates to:
  /// **'初露锋芒'**
  String get achievementLitMaster0Title;

  /// No description provided for @achievementLitMaster0Desc.
  ///
  /// In zh, this message translates to:
  /// **'点亮 5 个叶子技能'**
  String get achievementLitMaster0Desc;

  /// No description provided for @achievementLitMaster1Title.
  ///
  /// In zh, this message translates to:
  /// **'小有所成'**
  String get achievementLitMaster1Title;

  /// No description provided for @achievementLitMaster1Desc.
  ///
  /// In zh, this message translates to:
  /// **'点亮 10 个叶子技能'**
  String get achievementLitMaster1Desc;

  /// No description provided for @achievementLitMaster2Title.
  ///
  /// In zh, this message translates to:
  /// **'百炼成钢'**
  String get achievementLitMaster2Title;

  /// No description provided for @achievementLitMaster2Desc.
  ///
  /// In zh, this message translates to:
  /// **'点亮 50 个叶子技能'**
  String get achievementLitMaster2Desc;

  /// No description provided for @achievementLitMaster3Title.
  ///
  /// In zh, this message translates to:
  /// **'技能收藏家'**
  String get achievementLitMaster3Title;

  /// No description provided for @achievementLitMaster3Desc.
  ///
  /// In zh, this message translates to:
  /// **'点亮 100 个叶子技能'**
  String get achievementLitMaster3Desc;

  /// No description provided for @achievementFocusMaster0Title.
  ///
  /// In zh, this message translates to:
  /// **'初尝专注'**
  String get achievementFocusMaster0Title;

  /// No description provided for @achievementFocusMaster0Desc.
  ///
  /// In zh, this message translates to:
  /// **'完成 10 个番茄钟'**
  String get achievementFocusMaster0Desc;

  /// No description provided for @achievementFocusMaster1Title.
  ///
  /// In zh, this message translates to:
  /// **'专注践行者'**
  String get achievementFocusMaster1Title;

  /// No description provided for @achievementFocusMaster1Desc.
  ///
  /// In zh, this message translates to:
  /// **'完成 50 个番茄钟'**
  String get achievementFocusMaster1Desc;

  /// No description provided for @achievementFocusMaster2Title.
  ///
  /// In zh, this message translates to:
  /// **'专注大师'**
  String get achievementFocusMaster2Title;

  /// No description provided for @achievementFocusMaster2Desc.
  ///
  /// In zh, this message translates to:
  /// **'完成 200 个番茄钟'**
  String get achievementFocusMaster2Desc;

  /// No description provided for @achievementFocusMaster3Title.
  ///
  /// In zh, this message translates to:
  /// **'专注宗师'**
  String get achievementFocusMaster3Title;

  /// No description provided for @achievementFocusMaster3Desc.
  ///
  /// In zh, this message translates to:
  /// **'完成 500 个番茄钟'**
  String get achievementFocusMaster3Desc;

  /// No description provided for @achievementPersistence0Title.
  ///
  /// In zh, this message translates to:
  /// **'坚持一周'**
  String get achievementPersistence0Title;

  /// No description provided for @achievementPersistence0Desc.
  ///
  /// In zh, this message translates to:
  /// **'连续学习 7 天'**
  String get achievementPersistence0Desc;

  /// No description provided for @achievementPersistence1Title.
  ///
  /// In zh, this message translates to:
  /// **'月度坚持'**
  String get achievementPersistence1Title;

  /// No description provided for @achievementPersistence1Desc.
  ///
  /// In zh, this message translates to:
  /// **'连续学习 30 天'**
  String get achievementPersistence1Desc;

  /// No description provided for @achievementPersistence2Title.
  ///
  /// In zh, this message translates to:
  /// **'百日坚持'**
  String get achievementPersistence2Title;

  /// No description provided for @achievementPersistence2Desc.
  ///
  /// In zh, this message translates to:
  /// **'连续学习 100 天'**
  String get achievementPersistence2Desc;

  /// No description provided for @achievementChainMaster0Title.
  ///
  /// In zh, this message translates to:
  /// **'链路大师'**
  String get achievementChainMaster0Title;

  /// No description provided for @achievementChainMaster0Desc.
  ///
  /// In zh, this message translates to:
  /// **'完整点亮一条依赖链'**
  String get achievementChainMaster0Desc;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
