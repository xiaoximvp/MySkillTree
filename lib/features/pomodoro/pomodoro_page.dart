import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/generated/app_localizations.dart';
import '../../core/providers.dart';
import '../../core/theme/app_palette.dart';
import '../../data/models/skill_node.dart';
import '../../data/repositories/daily_log_repository.dart';
import '../../data/repositories/pomodoro_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/repositories/skill_repository.dart';
import '../../data/services/notification_service.dart';
import '../../widgets/common/common_widgets.dart';
import 'circular_timer_widget.dart';
import 'skill_picker_dialog.dart';
import 'timer_controller.dart';

/// 番茄钟专注页
class PomodoroPage extends ConsumerStatefulWidget {
  const PomodoroPage({super.key});

  @override
  ConsumerState<PomodoroPage> createState() => _PomodoroPageState();
}

class _PomodoroPageState extends ConsumerState<PomodoroPage> {
  final _controller = TimerController();
  final _pomoRepo = PomodoroRepository.instance;
  final _dailyLog = DailyLogRepository.instance;

  SkillNode? _linkedSkill;
  int _focusMinutes = 25;
  int _breakMinutes = 5;

  @override
  void initState() {
    super.initState();
    final settings = SettingsRepository.instance;
    _focusMinutes = settings.pomodoroFocus;
    _breakMinutes = settings.pomodoroBreak;
    _controller.onPhaseComplete = _onPhaseComplete;
    // 监听计时器变化 → 刷新 UI（核心：否则倒计时数字不更新）
    _controller.addListener(_onTimerChanged);
    // 记住上次选择的技能
    _restoreLinkedSkill();
    _applyScreenMode(settings);
  }

  /// 计时器 tick 时刷新页面
  void _onTimerChanged() {
    if (mounted) setState(() {});
  }

  /// 根据设置与运行状态应用系统 UI 模式（保持亮屏）
  void _applyScreenMode(SettingsRepository settings) {
    final keepOn = settings.keepScreenOn;
    final isFocusing = _controller.phase == PomodoroPhase.focus;
    // 专注中且开启保持亮屏 → 隐藏系统栏；否则恢复默认
    final hideBars = keepOn && isFocusing;
    SystemChrome.setEnabledSystemUIMode(
      hideBars ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
      overlays: hideBars ? [] : SystemUiOverlay.values,
    );
  }

  void _restoreLinkedSkill() {
    final stored = SettingsRepository.instance.getString('last_linked_skill');
    if (stored != null && stored.isNotEmpty) {
      final node = _findSkill(stored);
      if (node != null) setState(() => _linkedSkill = node);
    }
  }

  SkillNode? _findSkill(String name) {
    final nodes = SkillRepository.instance.getPersonalTreeNodes();
    for (final n in nodes) {
      if (n.name == name) return n;
    }
    return null;
  }

  @override
  void dispose() {
    _controller.removeListener(_onTimerChanged);
    _controller.dispose();
    // 恢复系统栏
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
      overlays: SystemUiOverlay.values,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = SettingsRepository.instance;

    final phase = _controller.phase;
    final running = _controller.isRunning;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🍅'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 8),
            // 关联技能
            _buildSkillBar(l10n, settings),
            const Spacer(),
            // 环形计时器
            CircularTimer(
              progress: _controller.progress,
              timeText: _formatTime(_controller.remaining),
              statusText: _statusText(l10n),
              color: phase == PomodoroPhase.break_
                  ? Colors.teal
                  : (phase == PomodoroPhase.focus
                      ? AppPalette.primary
                      : AppPalette.primary),
            ),
            const Spacer(),
            // 控制按钮
            _buildControls(l10n, settings, running),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSkillBar(AppLocalizations l10n, SettingsRepository settings) {
    final linked = _linkedSkill;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: InkWell(
        onTap: _pickSkill,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Text(linked?.icon ?? '📌', style: const TextStyle(fontSize: 20)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  linked?.name ?? '📴 ${l10n.pomoUnbound}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: linked != null ? FontWeight.w600 : FontWeight.w400,
                    color: linked != null
                        ? null
                        : Theme.of(context).colorScheme.outline,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusText(AppLocalizations l10n) {
    switch (_controller.phase) {
      case PomodoroPhase.focus:
        return _controller.paused ? '⏸ ${l10n.pomoPause}' : '🔥 ${l10n.pomoFocusingMsg}';
      case PomodoroPhase.break_:
        return _controller.paused ? '⏸ ${l10n.pomoPause}' : '🌿 ${l10n.pomoBreakMsg}';
      case PomodoroPhase.idle:
        return l10n.pomoReadyMsg;
    }
  }

  String _formatTime(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Widget _buildControls(
    AppLocalizations l10n,
    SettingsRepository settings,
    bool running,
  ) {
    final phase = _controller.phase;
    final isIdle = phase == PomodoroPhase.idle;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 重置
            IconButton.filledTonal(
              onPressed: isIdle ? null : _controller.reset,
              icon: const Icon(Icons.refresh),
              tooltip: l10n.pomoReset,
            ),
            const SizedBox(width: 24),
            // 开始/暂停
            SizedBox(
              width: 96,
              height: 96,
              child: FilledButton(
                onPressed: isIdle
                    ? () => _start(settings)
                    : (_controller.paused ? _controller.resume : _controller.pause),
                style: FilledButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: EdgeInsets.zero,
                ),
                child: Icon(
                  isIdle || _controller.paused ? Icons.play_arrow : Icons.pause,
                  size: 44,
                ),
              ),
            ),
            const SizedBox(width: 24),
            // 中止（记录已学时长）
            TextButton(
              onPressed: isIdle ? null : () => _abandon(l10n),
              child: Text(
                l10n.pomoStop,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // 时长设置（仅空闲时）
        if (isIdle)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _durationChip(
                icon: '🎯',
                label: '${l10n.pomoFocusDuration} ${settings.pomodoroFocus}${l10n.pomoMinutes}',
                onTap: () => _editDuration(context, isFocus: true),
              ),
              const SizedBox(width: 8),
              // 手动补录
              _durationChip(
                icon: '✍️',
                label: l10n.pomoManualAdd,
                onTap: () => _manualAdd(l10n),
              ),
            ],
          ),
      ],
    );
  }

  Widget _durationChip({
    required String icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ActionChip(
      avatar: Text(icon),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onPressed: onTap,
    );
  }

  /// 时长编辑：常见档位 + 自定义输入
  Future<void> _editDuration(BuildContext context, {required bool isFocus}) async {
    final l10n = AppLocalizations.of(context);
    final settings = SettingsRepository.instance;
    final current = isFocus ? settings.pomodoroFocus : settings.pomodoroBreak;

    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(isFocus ? l10n.pomoFocusDuration : l10n.pomoBreakDuration),
        children: [
          for (var v = 5; v <= 90; v += 5)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, v),
              child: Text(
                '$v ${l10n.pomoMinutes}${v == current ? ' ✓' : ''}',
              ),
            ),
          SimpleDialogOption(
            onPressed: () async {
              // 自定义输入
              Navigator.pop(ctx, null);
              final textCtrl = TextEditingController(
                text: current.toString(),
              );
              final custom = await showDialog<int>(
                context: ctx,
                builder: (c) => AlertDialog(
                  title: Text(l10n.pomoCustom),
                  content: TextField(
                    controller: textCtrl,
                    keyboardType: TextInputType.number,
                    autofocus: true,
                    decoration: const InputDecoration(
                      suffixText: '分钟',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c),
                      child: Text(l10n.cancel),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(
                        c,
                        int.tryParse(textCtrl.text.trim()) ?? current,
                      ),
                      child: Text(l10n.save),
                    ),
                  ],
                ),
              );
              if (custom != null && mounted) {
                _applyDuration(custom, isFocus: isFocus);
              }
            },
            child: Text('✏️ ${l10n.pomoCustom}'),
          ),
        ],
      ),
    );
    if (result == null) return;
    _applyDuration(result, isFocus: isFocus);
  }

  void _applyDuration(int minutes, {required bool isFocus}) {
    final settings = SettingsRepository.instance;
    final v = minutes.clamp(1, 480);
    if (isFocus) {
      settings.pomodoroFocus = v;
      _focusMinutes = v;
    } else {
      settings.pomodoroBreak = v;
      _breakMinutes = v;
    }
    setState(() {});
  }

  Future<void> _pickSkill() async {
    final l10n = AppLocalizations.of(context);
    if (_controller.phase != PomodoroPhase.idle) {
      showSnack(context, l10n.pomoReadyMsg);
      return;
    }
    final result = await showDialog<Object>(
      context: context,
      builder: (_) => const SkillPickerDialog(),
    );
    if (result == null) return; // 取消，保持原样
    if (result == SkillPickerDialog.skipTag) {
      // 不绑定技能：专注时长只计入用户总时长
      setState(() => _linkedSkill = null);
      SettingsRepository.instance.removeKey('last_linked_skill');
      showSnack(context, l10n.pomoSkipSkillHint);
      return;
    }
    if (result is SkillNode) {
      setState(() => _linkedSkill = result);
      SettingsRepository.instance.setString('last_linked_skill', result.name);
    }
  }

  Future<void> _start(SettingsRepository settings) async {
    final l10n = AppLocalizations.of(context);
    // 未绑定技能时允许直接开始（专注时间计入用户总时长）
    if (_linkedSkill == null) {
      final skip = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.pomoSelectSkill),
          content: Text(l10n.pomoStartWithoutSkill),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.pomoPickSkill),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.pomoStart),
            ),
          ],
        ),
      );
      if (skip == null) return; // 用户关闭弹窗
      if (!skip) {
        await _pickSkill();
        if (_linkedSkill == null) {
          showSnack(context, l10n.pomoSelectSkillHint);
          return;
        }
      }
    }
    setState(() {
      _focusMinutes = settings.pomodoroFocus;
      _breakMinutes = settings.pomodoroBreak;
    });
    _controller.startFocus(Duration(minutes: _focusMinutes));
    _applyScreenMode(settings);
  }

  Future<void> _abandon(AppLocalizations l10n) async {
    final ok = await showConfirmDialog(
      context,
      title: l10n.pomoStopTitle,
      message: l10n.pomoStopDesc,
      confirmText: l10n.pomoStop,
    );
    if (!ok) return;
    // 实际已专注分钟（至少 1 分钟才记录）
    final elapsedMinutes = _controller.elapsed.inMinutes;
    final was = _controller.abandon();
    _applyScreenMode(SettingsRepository.instance); // 退出专注恢复系统栏
    if (was == PomodoroPhase.focus && elapsedMinutes >= 1) {
      // 中止也记录已学时长（记入用户总时长）
      final skillNodeId = _linkedSkill?.nodeId ?? '';
      final skillName = _linkedSkill?.name ?? l10n.pomoUnbound;
      _pomoRepo.add(
        skillNodeId: skillNodeId,
        skillName: skillName,
        focusMinutes: elapsedMinutes,
        breakMinutes: 0,
        startTime: _controller.sessionStart ?? DateTime.now(),
        endTime: DateTime.now(),
        isCompleted: true,
        note: 'stopped',
      );
      _dailyLog.recordPomodoro(DateTime.now(), elapsedMinutes);
      ref.read(pomodoroVersionProvider.notifier).state++;
      ref.read(dailyLogVersionProvider.notifier).state++;
      showSnack(context, '${l10n.pomoStoppedRecorded} $elapsedMinutes${l10n.pomoMinutes}');
    }
  }

  /// 手动补录学习时间（用户学习时不带手机的场景）
  /// 支持选择绑定技能，或只记录时间
  Future<void> _manualAdd(AppLocalizations l10n) async {
    final minutesCtrl = TextEditingController(text: '30');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.pomoManualAdd),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.pomoManualAddHint),
            const SizedBox(height: 12),
            TextField(
              controller: minutesCtrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.pomoMinutes,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final m = int.tryParse(minutesCtrl.text.trim()) ?? 0;
              Navigator.pop(ctx, m);
            },
            child: Text(l10n.next),
          ),
        ],
      ),
    );
    if (result == null || result <= 0) return;
    final minutes = result;

    // 选择绑定技能（可跳过 = 只记录时间）
    final pick = await showDialog<Object>(
      context: context,
      builder: (_) => const SkillPickerDialog(),
    );
    if (pick == null) return; // 取消
    SkillNode? skill;
    if (pick != SkillPickerDialog.skipTag) {
      skill = pick as SkillNode;
    }

    final skillNodeId = skill?.nodeId ?? '';
    final skillName = skill?.name ?? l10n.pomoUnbound;
    _pomoRepo.add(
      skillNodeId: skillNodeId,
      skillName: skillName,
      focusMinutes: minutes,
      breakMinutes: 0,
      startTime: DateTime.now().subtract(Duration(minutes: minutes)),
      endTime: DateTime.now(),
      isCompleted: true,
      note: 'manual',
    );
    _dailyLog.recordPomodoro(DateTime.now(), minutes);
    ref.read(pomodoroVersionProvider.notifier).state++;
    ref.read(dailyLogVersionProvider.notifier).state++;
    showSnack(context, '${l10n.pomoStoppedRecorded} $minutes${l10n.pomoMinutes}');
  }

  Future<void> _onPhaseComplete(PomodoroPhase completed) async {
    final l10n = AppLocalizations.of(context);
    if (!mounted) return;

    if (completed == PomodoroPhase.focus) {
      // 记录完成（未绑定技能时记入用户总时长）
      final skillNodeId = _linkedSkill?.nodeId ?? '';
      final skillName = _linkedSkill?.name ?? l10n.pomoUnbound;
      _pomoRepo.add(
        skillNodeId: skillNodeId,
        skillName: skillName,
        focusMinutes: _focusMinutes,
        breakMinutes: _breakMinutes,
        startTime: _controller.sessionStart ?? DateTime.now(),
        endTime: DateTime.now(),
        isCompleted: true,
      );
      _dailyLog.recordPomodoro(DateTime.now(), _focusMinutes);
      ref.read(pomodoroVersionProvider.notifier).state++;
      ref.read(dailyLogVersionProvider.notifier).state++;
      // 通知
      try {
        await NotificationService.instance.show(
          id: 1001,
          title: '🍅 ${l10n.pomoFocusDone}',
          body: '${l10n.pomoFocus} ${_focusMinutes}${l10n.pomoMinutes}',
        );
      } catch (_) {}
      // 自动进入休息
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        _controller.startBreak(Duration(minutes: _breakMinutes));
      }
    } else if (completed == PomodoroPhase.break_) {
      try {
        await NotificationService.instance.show(
          id: 1002,
          title: l10n.pomoBreakDone,
          body: '💪',
        );
      } catch (_) {}
      // 休息结束回空闲
      if (mounted) {
        _controller.resetAll();
        _applyScreenMode(SettingsRepository.instance); // 恢复系统栏
      }
    }
  }
}
