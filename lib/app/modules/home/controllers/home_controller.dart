import 'dart:async';
import 'package:flutter/material.dart';
import 'package:focus_fit/app/modules/camera/view/camera_test_view.dart';
import 'package:focus_fit/app/modules/eyecare/views/eyecare_view.dart';
import 'package:focus_fit/app/modules/home/services/home_data_service.dart';
import 'package:focus_fit/app/modules/posture/controllers/posture_controller.dart';
import 'package:focus_fit/app/modules/posture/views/posture_view.dart';
import 'package:focus_fit/app/modules/productivity/views/productivity_view.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/user_repository.dart';
import '../views/history_view.dart';
import '../widgets/home_header.dart';
import '../widgets/overview_card.dart';
import '../widgets/recent_activities.dart';
import '../widgets/status_grid.dart';
import '../widgets/quick_actions.dart';

class HomeController extends GetxController {
  final PersistentTabController tabController = PersistentTabController(
    initialIndex: 0,
  );

  // Services
  final HomeDataService _dataService = HomeDataService();

  // User
  UserModel? currentUser;

  // REACTIVE STATE - FOCUS TIMER (Simplified)
  final RxInt _elapsedSeconds = 0.obs;
  final RxString _timerState = 'idle'.obs; // 'idle', 'running', 'paused'
  Timer? _timer;
  DateTime? _timerStartTime;
  int _accumulatedSeconds = 0;

  final RxString postureStatus = 'Waiting'.obs;
  final RxString postureCardStatus = 'Waiting'.obs;
  final RxString deskStatus = 'Not Connected'.obs;
  final RxString eyeDistance = '--'.obs;
  final RxInt postureScore = 0.obs;

  PostureController? _postureController;

  final RxInt focusSessions = 0.obs;
  final RxInt breaksTaken = 0.obs;

  final RxList<Map<String, String>> recentActivities =
      <Map<String, String>>[].obs;


  final RxString greeting = 'Good Morning'.obs;


  final List<Worker> _workers = [];


  final List<Map<String, String>> quickActions = const [
    {'icon': '⏱️', 'label': 'Start Focus'},
    {'icon': '👁️', 'label': 'Eye Exercise'},
    {'icon': '📐', 'label': 'Calibrate Desk'},
    {'icon': '📊', 'label': 'History'},
  ];

  // ============================================================
  // COMPUTED GETTERS
  // ============================================================

  String get focusTimeDisplay {
    final totalSeconds = _elapsedSeconds.value;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }

  String get focusTimeFullDisplay {
    final totalSeconds = _elapsedSeconds.value;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    }
    return '${minutes}m ${seconds}s';
  }

  double get focusProgress {
    final goal = _dataService.getDailyFocusGoal();
    if (goal == 0) return 0.0;
    return (_elapsedSeconds.value / goal).clamp(0.0, 1.0);
  }

  String get liveStatus {
    switch (_timerState.value) {
      case 'running':
        return 'Focusing';
      case 'paused':
        return 'Paused';
      case 'idle':
        return 'Ready';
      default:
        return 'Ready';
    }
  }


  @override
  void onInit() {
    super.onInit();
    print('🏠 [HOME] Initializing HomeController');

    checkAuthStatus();
    _loadData();
    _updateGreeting();

    // Initialize PostureController and sync data
    _initializePostureSync();
  }

@override
void onClose() {
  print('🏠 [HOME] Closing HomeController');

  _stopFocusTimer();

  _disposeWorkers();

  _postureListenersInitialized = false;

  super.onClose();
}

  void _initializePostureSync() {
    try {
      if (Get.isRegistered<PostureController>()) {
        _postureController = Get.find<PostureController>();
        print('✅ [HOME] Found existing PostureController');
        _syncWithPostureController();
      } else {
        print('🔄 [HOME] PostureController not found, creating...');
        _postureController = Get.put(PostureController());
        print('✅ [HOME] Created PostureController');
        Future.delayed(const Duration(milliseconds: 100), () {
          _syncWithPostureController();
        });
      }
    } catch (e) {
      print('❌ [HOME] Error with PostureController: $e');
      postureStatus.value = 'Not Connected';
      postureCardStatus.value = 'Not Connected';
      deskStatus.value = 'Not Connected';
      eyeDistance.value = '--';
    }
  }
  bool _postureListenersInitialized = false;

 void _syncWithPostureController() {
  if (_postureController == null) {
    print('❌ [HOME] PostureController is null');
    return;
  }

  print('🔄 [HOME] Syncing with PostureController...');


  postureStatus.value =
      _postureController!.currentPosture.value;

  postureScore.value =
      _postureController!.postureScore.value;

  eyeDistance.value =
      _postureController!.distance.value > 0
          ? '${_postureController!.distance.value.round()} cm'
          : '--';

  deskStatus.value =
      _postureController!.isConnected.value
          ? 'Connected'
          : 'Not Connected';

  _updatePostureCardStatus(
    _postureController!.postureScore.value,
  );

  if (_postureListenersInitialized) {
    print('ℹ️ [HOME] Posture listeners already initialized');
    return;
  }

  _postureListenersInitialized = true;

  print('🔗 [HOME] Creating PostureController listeners');

  // ------------------------------------------------------------
  // POSTURE
  // ------------------------------------------------------------

  final postureWorker = ever<String>(
    _postureController!.currentPosture,
    (value) {
      print('🔄 [HOME] Posture updated: $value');

      postureStatus.value = value;

      _updatePostureCardStatus(
        _postureController!.postureScore.value,
      );
    },
  );

  _workers.add(postureWorker);

  final scoreWorker = ever<int>(
    _postureController!.postureScore,
    (value) {
      print('🔄 [HOME] Posture score updated: $value');

      postureScore.value = value;

      _updatePostureCardStatus(value);
    },
  );

  _workers.add(scoreWorker);

  final distanceWorker = ever<int>(
    _postureController!.distance,
    (value) {
      print('🔄 [HOME] Distance updated: $value');

      eyeDistance.value =
          value > 0 ? '${value.round()} cm' : '--';
    },
  );

  _workers.add(distanceWorker);

  final connectionWorker = ever<bool>(
    _postureController!.isConnected,
    (connected) {
      print('🔄 [HOME] Connection updated: $connected');

      deskStatus.value =
          connected ? 'Connected' : 'Not Connected';

      if (!connected) {
        postureStatus.value = 'Disconnected';
        postureCardStatus.value = 'Disconnected';
      } else {
        _updatePostureCardStatus(
          _postureController!.postureScore.value,
        );
      }
    },
  );

  _workers.add(connectionWorker);

  print('✅ [HOME] Posture listeners initialized');
}
  void _updatePostureCardStatus(int score) {
    if (score >= 85) {
      postureCardStatus.value = 'Excellent';
    } else if (score >= 70) {
      postureCardStatus.value = 'Good';
    } else if (score >= 50) {
      postureCardStatus.value = 'Fair';
    } else if (score > 0) {
      postureCardStatus.value = 'Needs Attention';
    } else {
      postureCardStatus.value = 'Waiting';
    }
    print('📊 [HOME] Card status: ${postureCardStatus.value}');
  }

void _disposeWorkers() {
  for (final worker in _workers) {
    worker.dispose();
  }

  _workers.clear();

  _postureListenersInitialized = false;

  print('🧹 [HOME] Workers disposed');
}
  void checkAuthStatus() {
    currentUser = UserRepository().getCurrentUser();
    print('👤 [HOME] User: ${currentUser?.name ?? "Unknown"}');
  }

  void _loadData() {
    focusSessions.value = _dataService.getFocusSessions();
    breaksTaken.value = _dataService.getBreaksTaken();
    recentActivities.assignAll(_dataService.getActivities());
    _elapsedSeconds.value = _dataService.getTotalFocusSeconds();

    print(
      '📊 [HOME] Loaded: Sessions=${focusSessions.value}, Breaks=${breaksTaken.value}, Activities=${recentActivities.length}',
    );
  }

  void _updateGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) {
      greeting.value = 'Good Morning';
    } else if (hour < 17) {
      greeting.value = 'Good Afternoon';
    } else {
      greeting.value = 'Good Evening';
    }
    print('👋 [HOME] Greeting: ${greeting.value}');
  }

  void toggleFocusTimer() {
    print('🔄 [HOME] toggleFocusTimer called, state: ${_timerState.value}');
    if (_timerState.value == 'idle' || _timerState.value == 'paused') {
      startFocusTimer();
    } else if (_timerState.value == 'running') {
      pauseFocusTimer();
    }
  }

  void startFocusTimer() {
    if (_timerState.value == 'running') {
      print('⚠️ [HOME] Timer already running');
      return;
    }

    if (_timerState.value == 'paused') {
      _resumeFocusTimer();
      return;
    }

    print('✅ [HOME] Starting fresh timer');
    _timerState.value = 'running';
    _timerStartTime = DateTime.now();
    _accumulatedSeconds = 0;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tickFocusTimer();
    });

    _addActivity('Focus session started');
    print('⏱️ [HOME] Focus started - state: ${_timerState.value}');
  }

  void _resumeFocusTimer() {
    print('✅ [HOME] Resuming timer');
    _timerState.value = 'running';
    _timerStartTime = DateTime.now();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _tickFocusTimer();
    });

    _addActivity('Focus session resumed');
    print('⏱️ [HOME] Focus resumed - state: ${_timerState.value}');
  }

  void pauseFocusTimer() {
    if (_timerState.value != 'running') {
      print('⚠️ [HOME] Cannot pause - not running');
      return;
    }

    print('✅ [HOME] Pausing timer');
    _timer?.cancel();
    _timer = null;
    _timerState.value = 'paused';
    _accumulatedSeconds = _elapsedSeconds.value;

    _addActivity('Focus session paused');
    print(
      '⏱️ [HOME] Focus paused - state: ${_timerState.value}, accumulated: $_accumulatedSeconds',
    );
  }

  void stopFocusTimer() {
    if (_timerState.value == 'idle') {
      print('⚠️ [HOME] Timer already idle');
      return;
    }

    print('✅ [HOME] Stopping timer');
    _timer?.cancel();
    _timer = null;

    final totalSeconds = _elapsedSeconds.value;

    if (totalSeconds > 60) {
      _dataService.addFocusSeconds(totalSeconds);
      _dataService.incrementFocusSessions();
      focusSessions.value = _dataService.getFocusSessions();

      _addActivity('Focus session completed - ${focusTimeFullDisplay}');
      print('✅ [HOME] Focus completed: ${focusTimeFullDisplay}');
    }

    _timerState.value = 'idle';
    _elapsedSeconds.value = 0;
    _timerStartTime = null;
    _accumulatedSeconds = 0;
    print('⏱️ [HOME] Focus stopped - state: ${_timerState.value}');
  }

  void _stopFocusTimer() {
    _timer?.cancel();
    _timer = null;
    _timerState.value = 'idle';
    _timerStartTime = null;
    _accumulatedSeconds = 0;
    print('⏱️ [HOME] Focus timer stopped');
  }

  void _tickFocusTimer() {
    if (_timerStartTime == null) return;

    final now = DateTime.now();
    final elapsed = now.difference(_timerStartTime!).inSeconds;
    final totalSeconds = _accumulatedSeconds + elapsed;

    _elapsedSeconds.value = totalSeconds;

    final goal = _dataService.getDailyFocusGoal();
    if (totalSeconds >= goal) {
      stopFocusTimer();
      Get.snackbar(
        '🎉 Daily Focus Goal Reached!',
        'You\'ve completed your daily focus goal. Great job!',
        snackPosition: SnackPosition.BOTTOM,
        duration: const Duration(seconds: 4),
      );
    }
  }

void _addActivity(String activity) {
  final now = DateTime.now();

  final time =
      '${now.hour.toString().padLeft(2, '0')}:'
      '${now.minute.toString().padLeft(2, '0')}';

  _dataService.addActivity(time, activity);

  recentActivities.assignAll(
    _dataService.getActivities(),
  );

  print(
    '📝 [HOME] Activity: $activity at $time',
  );
}

  void handleQuickAction(String label) {
    print('🔄 [HOME] Quick action: $label');
    switch (label) {
      case 'Start Focus':
        toggleFocusTimer();
        break;
      case 'Eye Exercise':
        Get.to(const EyeCareView());
        _addActivity('Eye exercise opened');
        break;
      case 'Calibrate Desk':
        Get.to(const CameraTestView());
        _addActivity('Desk calibration started');
        break;
      case 'History':
        Get.to(const HistoryView());
        break;
      default:
        break;
    }
  }

void refreshData() {
  print('🔄 [HOME] Refreshing data...');

  _loadData();

  _updateGreeting();

  if (_postureController != null) {
    _syncWithPostureController();
  } else {
    _initializePostureSync();
  }

  print('✅ [HOME] Home data refreshed');

  Get.snackbar(
    'Refreshed',
    'Data updated successfully',
    snackPosition: SnackPosition.BOTTOM,
    duration: const Duration(seconds: 1),
  );
}

  List<Widget> get screens => [
    _buildHomeScreen(),
    const ProductivityView(),
    const EyeCareView(),
    const PostureView(),
  ];

  List<PersistentBottomNavBarItem> get navItems => [
    _buildNavItem(Icons.home_outlined, Icons.home, 'Home'),
    _buildNavItem(Icons.timer_outlined, Icons.timer, 'Productivity'),
    _buildNavItem(Icons.visibility_outlined, Icons.visibility, 'Eye Care'),
    _buildNavItem(Icons.person_outlined, Icons.person, 'Posture'),
  ];

  PersistentBottomNavBarItem _buildNavItem(
    IconData icon,
    IconData activeIcon,
    String label,
  ) {
    return PersistentBottomNavBarItem(
      activeColorSecondary: Theme.of(
        Get.context!,
      ).colorScheme.secondary.withValues(alpha: 0.35),

      icon: Column(
        children: [
          Icon(
            activeIcon,
            size: 26.w,
            color: Theme.of(Get.context!).colorScheme.primary,
          ),
          SizedBox(height: 2.h),
          Container(
            width: 20.w,
            height: 2.h,
            decoration: BoxDecoration(
              color: Theme.of(Get.context!).colorScheme.primary,
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              color: Theme.of(Get.context!).colorScheme.primary,
              fontSize: 9.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
      inactiveIcon: Column(
        children: [
          Icon(
            icon,
            size: 24.w,
            color: Theme.of(
              Get.context!,
            ).colorScheme.onSurface.withValues(alpha: 0.35),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(
              color: Theme.of(Get.context!).colorScheme.tertiary,
              fontSize: 9.sp,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
      activeColorPrimary: Theme.of(Get.context!).colorScheme.primary,
      inactiveColorPrimary: Theme.of(
        Get.context!,
      ).colorScheme.onSurface.withValues(alpha: 0.35),
    );
  }

  Widget _buildHomeScreen() {
    return Scaffold(
      backgroundColor: Theme.of(Get.context!).colorScheme.surface,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            refreshData();
          },
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Obx(
                  () => HomeHeader(
                    userName: currentUser?.name ?? "User",
                    greeting: greeting.value,
                    controller: this,
                  ),
                ),
                SizedBox(height: 20.h),
                // OVERVIEW CARD
                OverviewCard(controller: this),
                SizedBox(height: 20.h),
                // STATUS GRID - REACTIVE
                Obx(
                  () => StatusGrid(
                    posture: postureCardStatus.value,
                    eyeDistance: eyeDistance.value,
                    focusSessions: focusSessions.value.toString(),
                    breaksTaken: breaksTaken.value.toString(),
                  ),
                ),
                SizedBox(height: 20.h),
                // QUICK ACTIONS
                QuickActions(actions: quickActions, controller: this),
                SizedBox(height: 20.h),
                // RECENT ACTIVITY - REACTIVE
                Obx(
                  () => RecentActivity(
                    activities: List<Map<String, String>>.from(
                      recentActivities,
                    ),
                  ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
