import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/pomodoro_session.dart';
import '../services/pomodoro_storage_service.dart';

class ProductivityController extends GetxController {

  final PomodoroStorageService _storage = PomodoroStorageService();


  static const int _defaultDurationSeconds = 25 * 60; // 25 minutes

  final RxInt _remainingSeconds = _defaultDurationSeconds.obs;
  final RxInt _totalDurationSeconds = _defaultDurationSeconds.obs;

  // Timer state: 'idle', 'running', 'paused', 'completed'
  final RxString _timerState = 'idle'.obs;

  Timer? _timer;
  DateTime? _timerStartTime;
  DateTime? _timerPauseTime;
  int _elapsedBeforePause = 0;


  final RxList<PomodoroSession> _sessions = <PomodoroSession>[].obs;

  final RxInt todaySessionsObs = 0.obs;
  final RxInt totalSessionsObs = 0.obs;
  final RxDouble completionPercentageObs = 0.0.obs;
  final RxMap<String, double> weeklyProgress = <String, double>{}.obs;


  int get remainingSeconds => _remainingSeconds.value;
  int get totalDurationSeconds => _totalDurationSeconds.value;
  String get timerState => _timerState.value;
  String get timerDisplay => _formatTime(_remainingSeconds.value);

  double get timerProgress {
    if (_totalDurationSeconds.value == 0) return 0.0;
    return 1.0 - (_remainingSeconds.value / _totalDurationSeconds.value);
  }

  String get timerStatusText {
    switch (_timerState.value) {
      case 'running':
        return 'Focus Time';
      case 'paused':
        return 'Paused';
      case 'completed':
        return 'Completed! 🎉';
      default:
        return 'Ready';
    }
  }

  Color get timerStatusColor {
    switch (_timerState.value) {
      case 'running':
        return Get.theme.colorScheme.primary;
      case 'paused':
        return Get.theme.colorScheme.secondary;
      case 'completed':
        return Colors.green;
      default:
        return Get.theme.colorScheme.onSurface.withValues(alpha: 0.6);
    }
  }


  @override
  void onInit() {
    super.onInit();
    _loadSessions();
    _updateStats();
  }

  @override
  void onClose() {
    _stopTimer();
    super.onClose();
  }


  void startTimer() {
    if (_timerState.value == 'running') return;

    if (_timerState.value == 'paused') {
      _resumeTimer();
      return;
    }

    if (_remainingSeconds.value <= 0) {
      resetTimer();
      return;
    }

    _startFreshTimer();
  }

  void pauseTimer() {
    if (_timerState.value != 'running') return;

    _timer?.cancel();
    _timer = null;
    _timerPauseTime = DateTime.now();
    _timerState.value = 'paused';

    _updateStats();
  }

  void resetTimer() {
    _stopTimer();
    _remainingSeconds.value = _defaultDurationSeconds;
    _totalDurationSeconds.value = _defaultDurationSeconds;
    _timerState.value = 'idle';
    _timerStartTime = null;
    _timerPauseTime = null;
    _elapsedBeforePause = 0;

    _updateStats();
  }


  void _startFreshTimer() {
    _timerState.value = 'running';
    _timerStartTime = DateTime.now();
    _elapsedBeforePause = 0;
    _timerPauseTime = null;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tick();
    });

    _updateStats();
  }

  void _resumeTimer() {
    if (_timerPauseTime == null) return;

    final now = DateTime.now();
    final pauseDuration = now.difference(_timerPauseTime!).inSeconds;
    _elapsedBeforePause += pauseDuration;
    _timerPauseTime = null;

    _timerState.value = 'running';
    _timerStartTime = now.subtract(Duration(seconds: _elapsedBeforePause));

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tick();
    });

    _updateStats();
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    if (_remainingSeconds.value <= 0) {
      _completeTimer();
      return;
    }

    _remainingSeconds.value--;
    _updateStats();
  }

  void _completeTimer() {
    _stopTimer();
    _timerState.value = 'completed';
    _remainingSeconds.value = 0;

    _recordCompletedSession();

    Get.snackbar(
      'Pomodoro Complete! 🎉',
      'Great work! Take a short break.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 3),
    );

    _updateStats();
  }


  void _recordCompletedSession() {
    if (_timerStartTime == null) return;

    final session = PomodoroSession.completed(
      startTime: _timerStartTime!,
      endTime: DateTime.now(),
      durationSeconds: _totalDurationSeconds.value,
    );

    _sessions.add(session);
    _storage.addSession(session);
    _updateStats();
  }


  void _loadSessions() {
    final loaded = _storage.loadSessions();
    _sessions.assignAll(loaded);
  }

  void _updateStats() {
    todaySessionsObs.value = _getTodaySessions().length;

    totalSessionsObs.value = _sessions.where((s) => s.isCompleted).length;

    final started = _sessions.length;
    final completed = _sessions.where((s) => s.isCompleted).length;
    completionPercentageObs.value = started > 0
        ? (completed / started) * 100
        : 0.0;

    _updateWeeklyProgress();
  }

  List<PomodoroSession> _getTodaySessions() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return _sessions.where((session) {
      final sessionDate = DateTime(
        session.date.year,
        session.date.month,
        session.date.day,
      );
      return sessionDate == today && session.isCompleted;
    }).toList();
  }

  void _updateWeeklyProgress() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final Map<String, double> progress = {};

    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final daySessions = _sessions.where((session) {
        final sessionDate = DateTime(
          session.date.year,
          session.date.month,
          session.date.day,
        );
        return sessionDate == day && session.isCompleted;
      }).toList();

      const maxSessionsPerDay = 8;
      final normalizedValue = (daySessions.length / maxSessionsPerDay).clamp(
        0.0,
        1.0,
      );

      progress[dayNames[i]] = normalizedValue;
    }

    weeklyProgress.assignAll(progress);
  }


  String _formatTime(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }


  Map<String, double> getWeeklyProgress() {
    return Map.from(weeklyProgress);
  }

  double getDayProgress(String dayName) {
    return weeklyProgress[dayName] ?? 0.0;
  }


  void clearAllData() {
    _storage.clearAllSessions();
    _sessions.clear();
    _updateStats();
  }

  void addTestSession() {
    final now = DateTime.now();
    final session = PomodoroSession.completed(
      startTime: now.subtract(const Duration(minutes: 25)),
      endTime: now,
      durationSeconds: 25 * 60,
    );
    _sessions.add(session);
    _storage.addSession(session);
    _updateStats();
  }
}
