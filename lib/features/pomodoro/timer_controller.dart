import 'dart:async';

import 'package:flutter/foundation.dart';

/// 番茄钟状态
enum PomodoroPhase { idle, focus, break_ }

/// 计时器控制器：状态机 + 倒计时
class TimerController extends ChangeNotifier {
  Timer? _timer;
  Duration _remaining = Duration.zero;
  Duration _total = Duration.zero;
  PomodoroPhase _phase = PomodoroPhase.idle;
  bool _paused = false;
  int _completedFocus = 0;
  DateTime? _sessionStart;

  PomodoroPhase get phase => _phase;
  bool get paused => _paused;
  Duration get remaining => _remaining;
  Duration get total => _total;
  double get progress =>
      _total.inSeconds == 0 ? 0 : 1 - _remaining.inSeconds / _total.inSeconds;
  DateTime? get sessionStart => _sessionStart;

  /// 本会话已专注的时间（total - remaining）
  Duration get elapsed => _total - _remaining;

  /// 本会话已完成的专注轮数
  int get completedFocus => _completedFocus;

  /// 是否运行中（focus 或 break，未暂停）
  bool get isRunning => _phase != PomodoroPhase.idle && !_paused;

  /// 开始一轮专注
  void startFocus(Duration duration) {
    _stopTimer();
    _phase = PomodoroPhase.focus;
    _total = duration;
    _remaining = duration;
    _paused = false;
    _sessionStart = DateTime.now();
    _startTicker();
    notifyListeners();
  }

  /// 开始休息
  void startBreak(Duration duration) {
    _stopTimer();
    _phase = PomodoroPhase.break_;
    _total = duration;
    _remaining = duration;
    _paused = false;
    _startTicker();
    notifyListeners();
  }

  void pause() {
    if (!isRunning) return;
    _paused = true;
    _stopTimer();
    notifyListeners();
  }

  void resume() {
    if (_phase == PomodoroPhase.idle || !_paused) return;
    _paused = false;
    _startTicker();
    notifyListeners();
  }

  /// 重置当前阶段
  void reset() {
    _stopTimer();
    if (_phase != PomodoroPhase.idle) {
      _remaining = _total;
      _paused = false;
      _startTicker();
      notifyListeners();
    }
  }

  /// 放弃（返回放弃前的阶段）
  PomodoroPhase abandon() {
    _stopTimer();
    final was = _phase;
    _phase = PomodoroPhase.idle;
    _paused = false;
    notifyListeners();
    return was;
  }

  /// 回到空闲
  void resetAll() {
    _stopTimer();
    _phase = PomodoroPhase.idle;
    _paused = false;
    _remaining = Duration.zero;
    _completedFocus = 0;
    _sessionStart = null;
    notifyListeners();
  }

  void _startTicker() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remaining.inSeconds <= 1) {
        _stopTimer();
        _remaining = Duration.zero;
        notifyListeners();
        _onPhaseComplete();
      } else {
        _remaining -= const Duration(seconds: 1);
        notifyListeners();
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// 阶段完成回调（由页面注册）
  void Function(PomodoroPhase completed)? onPhaseComplete;

  void _onPhaseComplete() {
    if (_phase == PomodoroPhase.focus) {
      _completedFocus++;
    }
    onPhaseComplete?.call(_phase);
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
