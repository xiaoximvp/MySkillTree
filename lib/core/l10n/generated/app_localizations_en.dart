// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MySkillTree';

  @override
  String get appSlogan => 'Plan · Practice · Record · Reflect';

  @override
  String get tabSkillTree => 'Skills';

  @override
  String get tabFocus => 'Focus';

  @override
  String get tabTodo => 'Todo';

  @override
  String get tabDashboard => 'Dashboard';

  @override
  String get tabAchievements => 'Awards';

  @override
  String get tabProfile => 'Me';

  @override
  String get settings => 'Settings';

  @override
  String get todoEmpty => 'No todos yet, tap + to add';

  @override
  String get todoAdd => 'New todo';

  @override
  String get todoEdit => 'Edit todo';

  @override
  String get todoName => 'Todo name';

  @override
  String get todoContent => 'Content';

  @override
  String get todoSetDate => 'Set target date (optional)';

  @override
  String get todoRemain => 'in';

  @override
  String get todoOverdue => 'overdue';

  @override
  String get todoDays => 'days';

  @override
  String get todoDeleteConfirm => 'Delete todo';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get next => 'Next';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get add => 'Add';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get ok => 'OK';

  @override
  String get back => 'Back';

  @override
  String get search => 'Search';

  @override
  String get loading => 'Loading...';

  @override
  String get empty => 'Nothing here yet';

  @override
  String get saved => 'Saved';

  @override
  String get done => 'Done';

  @override
  String get skillHumanTree => 'Human Library';

  @override
  String get skillMyTree => 'My Skills';

  @override
  String get skillHideUnlit => 'Hide unlit';

  @override
  String get skillImport => 'Import';

  @override
  String get skillExport => 'Export';

  @override
  String get skillAiGenerate => 'AI Generate';

  @override
  String get skillAddRoot => 'New category';

  @override
  String get skillAddChild => 'Add child';

  @override
  String get skillRate => 'Rate';

  @override
  String get skillRename => 'Rename';

  @override
  String get skillNotRated => 'Not rated';

  @override
  String get skillAware => 'Aware';

  @override
  String get skillFamiliar => 'Familiar';

  @override
  String get skillProficient => 'Proficient';

  @override
  String get skillExpert => 'Expert';

  @override
  String get skillTestBased => 'Test-based';

  @override
  String get skillManualBased => 'Manual';

  @override
  String get skillBorrow => 'Borrow to my tree';

  @override
  String get skillBorrowed => 'Borrowed';

  @override
  String get skillInProgress => 'In progress';

  @override
  String get skillMastered => 'Mastered';

  @override
  String get skillNodeName => 'Skill name';

  @override
  String get skillNodeIcon => 'Icon';

  @override
  String get skillNodeColor => 'Color';

  @override
  String get skillClearIcon => 'Clear icon';

  @override
  String get skillIconOptional => 'Icon (optional)';

  @override
  String get skillHideIcon => 'No icon';

  @override
  String get skillNodeDesc => 'Description';

  @override
  String get skillCategory => 'Category';

  @override
  String get skillDescription => 'Description';

  @override
  String get skillStudyAdvice => 'Study advice';

  @override
  String get skillEditInfo => 'Edit notes / advice';

  @override
  String get skillDescHint =>
      'What is this skill (supports links [text](https://...))';

  @override
  String get skillAdviceHint =>
      'How to learn: steps, resources, practice (supports links [text](https://...))';

  @override
  String get skillLinkHint =>
      'Supports Markdown links [text](url) or plain URLs; tap to open in browser';

  @override
  String get skillInfoSaved => 'Notes & advice saved ✅';

  @override
  String get skillRenameCategory => 'Rename category';

  @override
  String get skillDeleteCategoryDesc =>
      'Deleting this category will also delete all skills under it. This cannot be undone.';

  @override
  String get skillCount => 'skills';

  @override
  String get skillLevel => 'Level';

  @override
  String get skillDeleteConfirmTitle => 'Delete this skill?';

  @override
  String get skillDeleteConfirmDesc =>
      'This cannot be undone. Children will also be deleted.';

  @override
  String get skillNoChildren => 'No children yet, tap + to add';

  @override
  String get skillLongPressHint => 'Long-press a node to rate / edit / delete';

  @override
  String get skillTreeEmpty =>
      'Your skill tree is empty\nTap + to create one, or borrow from the Human Library';

  @override
  String get skillRateTitle => 'Light up';

  @override
  String get skillRateHint =>
      'Choose your mastery level to light up this skill';

  @override
  String get skillUnlitHint => 'Unlit - not counted in learning stats yet';

  @override
  String get skillLit => 'Lit';

  @override
  String get skillLitHint => 'Counted in learning stats. Tap to unlight';

  @override
  String get skillUnlit => 'Unlit';

  @override
  String get skillAiGenerateTitle => 'AI Generate Skill Tree';

  @override
  String get skillAiGenerateHint =>
      'e.g. What skills do I need to become an indie game developer?';

  @override
  String get skillAiGenerateBtn => 'Generate';

  @override
  String get skillAiGenerating => 'Generating skill tree...';

  @override
  String get skillAiFailed =>
      'AI returned an error. Retry or check your config.';

  @override
  String get skillAiParsed => 'AI generated. You can edit before saving.';

  @override
  String get skillAiSaveTitle => 'Save the generated skill tree?';

  @override
  String get skillAiNeedKey => 'Please set your API Key in Settings first';

  @override
  String get skillSortMode => 'Sorting mode (pick 2 sibling nodes)';

  @override
  String get skillSortDone => 'Done sorting';

  @override
  String get skillShowSkeleton => 'Show skeleton';

  @override
  String get skillSkeletonHint =>
      'Skeleton view: all categories and lit skills (with paths)';

  @override
  String get pomoFocus => 'Focusing';

  @override
  String get pomoBreak => 'Break';

  @override
  String get pomoReady => 'Ready';

  @override
  String get pomoStart => 'Start';

  @override
  String get pomoPause => 'Pause';

  @override
  String get pomoResume => 'Resume';

  @override
  String get pomoReset => 'Reset';

  @override
  String get pomoAbandon => 'Give up';

  @override
  String get pomoFocusingMsg => 'Stay focused, you got this!';

  @override
  String get pomoBreakMsg => 'Take a break~';

  @override
  String get pomoReadyMsg => 'Ready';

  @override
  String get pomoSelectSkill => 'Select a skill';

  @override
  String get pomoSelectSkillHint => 'Pick an in-progress skill from your tree';

  @override
  String get pomoNoSkill =>
      'No in-progress skills. Create or borrow one in the skill tree first';

  @override
  String get pomoFocusDuration => 'Focus';

  @override
  String get pomoBreakDuration => 'Break';

  @override
  String get pomoFocusDone => 'Focus complete, take a break 🎉';

  @override
  String get pomoBreakDone => 'Break over, keep going!';

  @override
  String get pomoAbandonTitle => 'Abandon this focus session?';

  @override
  String get pomoAbandonDesc => 'This will be recorded as an interruption';

  @override
  String get pomoStop => 'Stop';

  @override
  String get pomoStopTitle => 'Stop this focus session?';

  @override
  String get pomoStopDesc =>
      'Your focused time will be recorded and counted toward your total';

  @override
  String get pomoStoppedRecorded => 'Recorded focus';

  @override
  String get pomoManualAdd => 'Manual add';

  @override
  String get pomoManualAddHint =>
      'Studied without your phone? Log your time here';

  @override
  String get pomoMinutes => 'min';

  @override
  String get pomoCompletedRecorded => 'Session recorded';

  @override
  String get pomoGoToSkillTree => 'Go to skills';

  @override
  String get pomoSkipSkill => 'Without a skill';

  @override
  String get pomoSkipSkillHint => 'Focus time counts toward your total only';

  @override
  String get pomoCustom => 'Custom';

  @override
  String get pomoStartWithoutSkill =>
      'No skill linked. Focus time will only count toward your total. Continue?';

  @override
  String get pomoPickSkill => 'Pick a skill';

  @override
  String get pomoUnbound => 'Unlinked focus';

  @override
  String get filterAll => 'All';

  @override
  String get filterInProgress => 'In progress';

  @override
  String get filterLit => 'Lit';

  @override
  String get setAbout => 'About';

  @override
  String get setVersion => 'Version';

  @override
  String get dashTitle => 'Dashboard';

  @override
  String get dashMonthTotal => 'This month';

  @override
  String get dashMonthLit => 'Skills lit';

  @override
  String get dashMonthPomo => 'Pomodoros';

  @override
  String get dashNoChange => 'No changes that day. Go learn something! 🌱';

  @override
  String get dashSkillLog => 'Skill Log';

  @override
  String get dashToday => 'Today';

  @override
  String get dashMinutes => 'min';

  @override
  String get dashStreak => 'Streak';

  @override
  String get dashStreakDays => 'days';

  @override
  String get dashHeatmapLegend => 'Less → More';

  @override
  String get achTitle => 'Achievements';

  @override
  String get achUnlockedAll => 'Unlocked';

  @override
  String get achUnlocked => 'Unlocked';

  @override
  String get achLocked => 'Locked';

  @override
  String get achCongrats => 'Achievement Unlocked';

  @override
  String get achShare => 'Share';

  @override
  String get achProgress => 'Progress';

  @override
  String get achEmpty => 'No custom achievements';

  @override
  String get achCreateCustom => 'Create custom achievement';

  @override
  String get achCustomName => 'Name';

  @override
  String get achCustomIcon => 'Icon (emoji)';

  @override
  String get achCustomDesc => 'Condition description';

  @override
  String get achAchieved => 'Achieved';

  @override
  String get achTapToDetail => 'Tap for details';

  @override
  String get achUnlockAt => 'Unlocked at';

  @override
  String get achLitMaster => 'Lit Master';

  @override
  String get achFocusMaster => 'Focus Master';

  @override
  String get achChainMaster => 'Chain Master';

  @override
  String get achPersistence => 'Perseverance';

  @override
  String get achCustom => 'Custom';

  @override
  String get profileNickname => 'Nickname';

  @override
  String get profileBio => 'Bio';

  @override
  String get profileBioHint => 'One-liner about you';

  @override
  String get profileGoal => 'Long-term goal';

  @override
  String get profileGoalHint => 'e.g. Become a full-stack engineer';

  @override
  String get profileRadar => 'Attributes';

  @override
  String get profileAiAnalysis => 'AI Deep Analysis';

  @override
  String get profileAiEnhanced => 'AI Enhanced';

  @override
  String get profileFormula => 'Formula';

  @override
  String get profileViewDetails => 'View details';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileRadarSourceLocal => 'Local formula';

  @override
  String get profileRadarSourceAi => 'AI analysis';

  @override
  String get profileAiComment => 'AI Comment';

  @override
  String get profileAiAnalyzing => 'AI is analyzing your skill tree...';

  @override
  String get profileAiNeedKey => 'Please set your API Key in Settings first';

  @override
  String get profileAiNeedLit =>
      'Please light up at least one skill node first';

  @override
  String get profileAiAnalysisDone => 'AI analysis complete';

  @override
  String get profileRadarLogic => 'Logic';

  @override
  String get profileRadarCreativity => 'Creativity';

  @override
  String get profileRadarExecution => 'Execution';

  @override
  String get profileRadarCommunication => 'Communication';

  @override
  String get profileRadarFocus => 'Focus';

  @override
  String profileLevelSummary(Object count) {
    return '$count skills lit';
  }

  @override
  String profilePomodoroSummary(Object count) {
    return '$count pomodoros completed';
  }

  @override
  String get setLanguage => 'Language';

  @override
  String get setTheme => 'Theme';

  @override
  String get setAiConfig => 'AI Config';

  @override
  String get setApiKey => 'API Key';

  @override
  String get setBaseUrl => 'Base URL';

  @override
  String get setModel => 'Model';

  @override
  String get setNotification => 'Notifications';

  @override
  String get setKeepScreenOn => 'Keep screen on while focusing';

  @override
  String get setDbSize => 'Database size';

  @override
  String get setExportAll => 'Export all data';

  @override
  String get setImportData => 'Import data';

  @override
  String get setLangZh => '简体中文';

  @override
  String get setLangEn => 'English';

  @override
  String get setThemeSystem => 'System';

  @override
  String get setThemeLight => 'Light';

  @override
  String get setThemeDark => 'Dark';

  @override
  String get setAiHint =>
      'Supports OpenAI and compatible APIs (e.g. DeepSeek). Leave blank for defaults';

  @override
  String get setBaseUrlHint => 'https://api.openai.com/v1';

  @override
  String get setModelHint => 'gpt-3.5-turbo / deepseek-chat';

  @override
  String get setApiKeyHint => 'sk-...';

  @override
  String get setExportSuccess => 'Data exported';

  @override
  String get setImportSuccess => 'Imported successfully';

  @override
  String get setImportFail => 'Import failed - invalid file format';

  @override
  String get setExportFail => 'Export failed';

  @override
  String get setConfirmImport =>
      'Import will overwrite current data. Continue?';

  @override
  String get setNeedNetwork => 'Network connection required';

  @override
  String get setPreviewMode =>
      'Preview mode: database unavailable (UI preview only on this platform)';

  @override
  String get achievementLitMaster0Title => 'First Spark';

  @override
  String get achievementLitMaster0Desc => 'Light up 5 leaf skills';

  @override
  String get achievementLitMaster1Title => 'Getting There';

  @override
  String get achievementLitMaster1Desc => 'Light up 10 leaf skills';

  @override
  String get achievementLitMaster2Title => 'Forged in Fire';

  @override
  String get achievementLitMaster2Desc => 'Light up 50 leaf skills';

  @override
  String get achievementLitMaster3Title => 'Skill Collector';

  @override
  String get achievementLitMaster3Desc => 'Light up 100 leaf skills';

  @override
  String get achievementFocusMaster0Title => 'First Taste of Focus';

  @override
  String get achievementFocusMaster0Desc => 'Complete 10 pomodoros';

  @override
  String get achievementFocusMaster1Title => 'Focus Practitioner';

  @override
  String get achievementFocusMaster1Desc => 'Complete 50 pomodoros';

  @override
  String get achievementFocusMaster2Title => 'Focus Master';

  @override
  String get achievementFocusMaster2Desc => 'Complete 200 pomodoros';

  @override
  String get achievementFocusMaster3Title => 'Focus Grandmaster';

  @override
  String get achievementFocusMaster3Desc => 'Complete 500 pomodoros';

  @override
  String get achievementPersistence0Title => 'One Week Strong';

  @override
  String get achievementPersistence0Desc => 'Study 7 days in a row';

  @override
  String get achievementPersistence1Title => 'Monthly Grind';

  @override
  String get achievementPersistence1Desc => 'Study 30 days in a row';

  @override
  String get achievementPersistence2Title => '100-Day Warrior';

  @override
  String get achievementPersistence2Desc => 'Study 100 days in a row';

  @override
  String get achievementChainMaster0Title => 'Chain Master';

  @override
  String get achievementChainMaster0Desc => 'Fully light up a dependency chain';
}
