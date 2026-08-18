// ignore_for_file: unused_field

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../models/eye_exercise.dart';

class EyeCareController extends GetxController {

  // 20-20-20 TIMER
  static const int _twentyMinuteSeconds = 20 * 60;

  final RxInt _remainingSeconds = _twentyMinuteSeconds.obs;
  final RxInt _elapsedSeconds = 0.obs;
  final RxString _timerState =
      'idle'.obs; // 'idle', 'running', 'paused', 'break'

  Timer? _twentyTimer;
  DateTime? _timerStartTime;
  DateTime? _timerPauseTime;
  int _elapsedBeforePause = 0;

  // EXERCISE TIMER
  final Rx<EyeExercise?> _currentExercise = Rx<EyeExercise?>(null);
  final RxInt _exerciseRemainingSeconds = 0.obs;
  final RxString _exerciseState =
      'idle'.obs; // 'idle', 'running', 'paused', 'completed'
  Timer? _exerciseTimer;
  DateTime? _exerciseStartTime;
  DateTime? _exercisePauseTime;
  int _exerciseElapsedBeforePause = 0;

  // UI GETTERS - 20-20-20 TIMER
  int get remainingSeconds => _remainingSeconds.value;
  int get elapsedSeconds => _elapsedSeconds.value;
  String get timerState => _timerState.value;

  String get timerDisplay {
    final minutes = (_remainingSeconds.value ~/ 60).toString();
    final seconds = (_remainingSeconds.value % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  double get progress {
    if (_twentyMinuteSeconds == 0) return 0.0;
    return (_elapsedSeconds.value / _twentyMinuteSeconds).clamp(0.0, 1.0);
  }

  String get nextBreakText {
    final remaining = _remainingSeconds.value;
    if (remaining <= 0) return 'Break time! 🎉';

    final minutes = remaining ~/ 60;
    final seconds = remaining % 60;

    if (minutes > 0) {
      return 'In $minutes min';
    } else {
      return 'In $seconds sec';
    }
  }

  String get elapsedText {
    final elapsed = _elapsedSeconds.value;
    final minutes = elapsed ~/ 60;
    final seconds = elapsed % 60;

    if (minutes > 0) {
      return '$minutes min used';
    } else {
      return '$seconds sec used';
    }
  }

  bool get isTimerRunning => _timerState.value == 'running';
  bool get isTimerPaused => _timerState.value == 'paused';
  bool get isBreakTime => _timerState.value == 'break';

  // UI GETTERS - EXERCISE
  EyeExercise? get currentExercise => _currentExercise.value;
  int get exerciseRemainingSeconds => _exerciseRemainingSeconds.value;
  String get exerciseState => _exerciseState.value;

  String get exerciseDisplay {
    final minutes = (_exerciseRemainingSeconds.value ~/ 60).toString().padLeft(
      2,
      '0',
    );
    final seconds = (_exerciseRemainingSeconds.value % 60).toString().padLeft(
      2,
      '0',
    );
    return '$minutes:$seconds';
  }

  double get exerciseProgress {
    if (_currentExercise.value == null) return 0.0;
    final total = _currentExercise.value!.durationSeconds;
    if (total == 0) return 0.0;
    return 1.0 - (_exerciseRemainingSeconds.value / total);
  }

  bool get isExerciseRunning => _exerciseState.value == 'running';
  bool get isExercisePaused => _exerciseState.value == 'paused';
  bool get isExerciseCompleted => _exerciseState.value == 'completed';

  // INITIALIZATION
  @override
  void onInit() {
    super.onInit();
    startTwentyTimer();
  }

  @override
  void onClose() {
    _stopTwentyTimer();
    _stopExerciseTimer();
    super.onClose();
  }

  // 20-20-20 TIMER CONTROL
  void startTwentyTimer() {
    if (_timerState.value == 'running') return;

    if (_timerState.value == 'paused') {
      _resumeTwentyTimer();
      return;
    }

    if (_remainingSeconds.value <= 0) {
      resetTwentyTimer();
      return;
    }

    _startFreshTwentyTimer();
  }

  void _startFreshTwentyTimer() {
    _timerState.value = 'running';
    _timerStartTime = DateTime.now();
    _elapsedBeforePause = 0;
    _timerPauseTime = null;

    _twentyTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tickTwentyTimer();
    });
  }

  void _resumeTwentyTimer() {
    if (_timerPauseTime == null) return;

    final now = DateTime.now();
    final pauseDuration = now.difference(_timerPauseTime!).inSeconds;
    _elapsedBeforePause += pauseDuration;
    _timerPauseTime = null;

    _timerState.value = 'running';
    _timerStartTime = now.subtract(Duration(seconds: _elapsedBeforePause));

    _twentyTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tickTwentyTimer();
    });
  }

  void pauseTwentyTimer() {
    if (_timerState.value != 'running') return;

    _twentyTimer?.cancel();
    _twentyTimer = null;
    _timerPauseTime = DateTime.now();
    _timerState.value = 'paused';
  }

  void resetTwentyTimer() {
    _stopTwentyTimer();
    _remainingSeconds.value = _twentyMinuteSeconds;
    _elapsedSeconds.value = 0;
    _timerState.value = 'idle';
    _timerStartTime = null;
    _timerPauseTime = null;
    _elapsedBeforePause = 0;
  }

  void _stopTwentyTimer() {
    _twentyTimer?.cancel();
    _twentyTimer = null;
  }

  void _tickTwentyTimer() {
    if (_remainingSeconds.value <= 0) {
      _completeTwentyTimer();
      return;
    }

    _remainingSeconds.value--;
    _elapsedSeconds.value = _twentyMinuteSeconds - _remainingSeconds.value;
  }

  void _completeTwentyTimer() {
    _stopTwentyTimer();
    _timerState.value = 'break';
    _remainingSeconds.value = 0;
    _elapsedSeconds.value = _twentyMinuteSeconds;

    _showBreakReminder();
  }

  void _showBreakReminder() {
    Get.dialog(
      AlertDialog(
        title: const Text('👀 Time for an Eye Break!'),
        content: const Text(
          'Look away from your screen for 20 seconds. '
          'Focus on something at least 20 feet away.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              resetTwentyTimer();
              startTwentyTimer();
            },
            child: const Text('OK, Done'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  // EXERCISE TIMER CONTROL
  void startExercise(EyeExercise exercise) {
    if (_exerciseState.value == 'running' || _exerciseState.value == 'paused') {
      _stopExerciseTimer();
    }

    _currentExercise.value = exercise;
    _exerciseRemainingSeconds.value = exercise.durationSeconds;
    _exerciseState.value = 'idle';
    _exerciseStartTime = null;
    _exercisePauseTime = null;
    _exerciseElapsedBeforePause = 0;

    _startExerciseTimer();
  }

  void _startExerciseTimer() {
    if (_exerciseState.value == 'running') return;

    if (_exerciseState.value == 'paused') {
      _resumeExerciseTimer();
      return;
    }

    if (_exerciseRemainingSeconds.value <= 0) {
      return;
    }

    _exerciseState.value = 'running';
    _exerciseStartTime = DateTime.now();
    _exerciseElapsedBeforePause = 0;
    _exercisePauseTime = null;

    _exerciseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tickExerciseTimer();
    });
  }

  void _resumeExerciseTimer() {
    if (_exercisePauseTime == null) return;

    final now = DateTime.now();
    final pauseDuration = now.difference(_exercisePauseTime!).inSeconds;
    _exerciseElapsedBeforePause += pauseDuration;
    _exercisePauseTime = null;

    _exerciseState.value = 'running';
    _exerciseStartTime = now.subtract(
      Duration(seconds: _exerciseElapsedBeforePause),
    );

    _exerciseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tickExerciseTimer();
    });
  }

  void pauseExerciseTimer() {
    if (_exerciseState.value != 'running') return;

    _exerciseTimer?.cancel();
    _exerciseTimer = null;
    _exercisePauseTime = DateTime.now();
    _exerciseState.value = 'paused';
  }

  void resetExerciseTimer() {
    _stopExerciseTimer();
    _exerciseState.value = 'idle';
    _exerciseRemainingSeconds.value =
        _currentExercise.value?.durationSeconds ?? 0;
    _exerciseStartTime = null;
    _exercisePauseTime = null;
    _exerciseElapsedBeforePause = 0;
  }

  void _stopExerciseTimer() {
    _exerciseTimer?.cancel();
    _exerciseTimer = null;
  }

  void _tickExerciseTimer() {
    if (_exerciseRemainingSeconds.value <= 0) {
      _completeExerciseTimer();
      return;
    }

    _exerciseRemainingSeconds.value--;
  }

  void _completeExerciseTimer() {
    _stopExerciseTimer();
    _exerciseState.value = 'completed';
    _exerciseRemainingSeconds.value = 0;

    Get.snackbar(
      '✅ Exercise Complete!',
      'Great job! Your eyes will thank you.',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 2),
    );
  }

  void showExerciseDialog(EyeExercise exercise) {
    if (_exerciseState.value == 'running' || _exerciseState.value == 'paused') {
      _stopExerciseTimer();
      _exerciseState.value = 'idle';
    }

    _currentExercise.value = exercise;
    _exerciseRemainingSeconds.value = exercise.durationSeconds;
    _exerciseState.value = 'idle';

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            color: Get.theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [CloseButton(color: Colors.red)],
              ),
              // Exercise Icon and Name
              Text(exercise.icon, style: TextStyle(fontSize: 48.sp)),
              SizedBox(height: 8.h),
              Text(
                exercise.name,
                style: TextStyle(
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: Get.theme.colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 4.h),
              Text(
                exercise.description,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16.h),
              // Timer Display
              Obx(
                () => Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 80.w,
                      height: 80.w,
                      child: CircularProgressIndicator(
                        value: exerciseProgress,
                        strokeWidth: 6.w,
                        backgroundColor: Get.theme.colorScheme.onSurface
                            .withValues(alpha: 0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          exerciseState == 'completed'
                              ? Colors.green
                              : Get.theme.colorScheme.primary,
                        ),
                      ),
                    ),
                    Text(
                      exerciseDisplay,
                      style: TextStyle(
                        fontSize: 22.sp,
                        fontWeight: FontWeight.w700,
                        color: Get.theme.colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.h),
              // Control Buttons
              Obx(() {
                final state = exerciseState;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (state == 'idle' || state == 'paused')
                      _buildExerciseButton(
                        icon: Icons.play_arrow,
                        label: state == 'paused' ? 'Resume' : 'Start',
                        onPressed: _startExerciseTimer,
                      ),
                    if (state == 'running')
                      _buildExerciseButton(
                        icon: Icons.pause,
                        label: 'Pause',
                        onPressed: pauseExerciseTimer,
                      ),
                    if (state == 'running' || state == 'paused')
                      SizedBox(width: 8.w),
                    if (state == 'running' || state == 'paused')
                      _buildExerciseButton(
                        icon: Icons.refresh,
                        label: 'Reset',
                        onPressed: resetExerciseTimer,
                        isSecondary: true,
                      ),
                    if (state == 'completed')
                      _buildExerciseButton(
                        icon: Icons.check,
                        label: 'Done',
                        onPressed: () {
                          resetExerciseTimer();
                          Get.back();
                        },
                        isSuccess: true,
                      ),
                  ],
                );
              }),
            ],
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  Widget _buildExerciseButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isSecondary = false,
    bool isSuccess = false,
  }) {
    Color color;
    if (isSuccess) {
      color = Colors.green;
    } else if (isSecondary) {
      color = Get.theme.colorScheme.onSurface.withValues(alpha: 0.6);
    } else {
      color = Get.theme.colorScheme.primary;
    }

    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16.w),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }
}
