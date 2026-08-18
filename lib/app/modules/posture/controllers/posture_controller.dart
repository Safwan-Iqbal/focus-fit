import 'dart:async';
import 'dart:typed_data';

import 'package:get/get.dart';

import '../../../data/services/esp32_camera_service.dart';
import '../../../data/services/notification_service.dart';
import '../services/posture_detection_service.dart';
import '../models/posture_data.dart';

class PostureController extends GetxController {
  String _lastNotifiedPosture = '';
  DateTime? _lastPostureNotificationTime;

  static const Duration _postureNotificationCooldown = Duration(seconds: 60);
  late final Esp32CameraService cameraService;

  late final PostureDetectionService detectionService;

  static const String cameraBaseUrl = 'http://10.168.141.140';

  final isCollapsed = true.obs;

  void toggleCollapse() {
    isCollapsed.toggle();
  }

  // DEBUG DATA
  final debugData = Rxn<PostureDebugData>();

  // CONNECTION STATE
  final isConnected = false.obs;

  final isConnecting = false.obs;

  final isProcessing = false.obs;


  final analysisStatus = 'Initializing'.obs;

  final errorMessage = Rxn<String>();

  final lastAnalysisTime = 'Never'.obs;

  final frameSize = 0.obs;

  final personDetected = false.obs;

  final mlKitReady = false.obs;

  // CAMERA FRAME
  final Rxn<Uint8List> currentFrame = Rxn<Uint8List>();

  final frameRate = 0.obs;

  int _frameCount = 0;

  Timer? _frameRateTimer;

  // POSTURE DATA
  final postureScore = 0.obs;

  final currentPosture = 'Waiting'.obs;

  final neckAngle = 0.obs;

  final shoulderLevel = 0.obs;

  final headTilt = 0.obs;

  // DISTANCE
  final distance = 0.obs;

  String get distanceDisplay {
    if (distance.value <= 0) {
      return '-- cm';
    }

    return '${distance.value} cm';
  }

  // SESSION DATA
  final sittingTime = '0m'.obs;

  final alertsToday = 0.obs;

  final lastUpdated = 'Never'.obs;

  int _alertCountToday = 0;

  String _lastAlertDate = '';

  bool _alertCountedForCurrentEpisode = false;

  // HISTORY

  final history = <Map<String, dynamic>>[].obs;

  String _lastHistoryStatus = '';

  int _historySampleCounter = 0;

  static const int _historySampleInterval = 5;

  // TIPS

  final currentTipIndex = 0.obs;

  final List<String> tips = [
    'Keep your monitor at eye level to prevent neck strain.',
    'Sit with your back fully supported against the chair.',
    'Relax your shoulders and keep them down.',
    'Keep feet flat on the floor for better circulation.',
    'Take a 2-minute break every 30 minutes.',
    'Position your keyboard so your elbows are at 90 degrees.',
  ];

  // ANALYSIS LOOP

  Timer? _analysisTimer;

  Timer? _connectionTimer;

  Timer? _sittingTimer;

  bool _isDetectionInitialized = false;

  static const Duration _analysisInterval = Duration(milliseconds: 700);

  // SITTING TIMER

  int _sittingSeconds = 0;

  // INITIALIZATION

  @override
  void onInit() {
    super.onInit();

    print('🚀 [POSTURE] Initializing');

    analysisStatus.value = 'Initializing';

    cameraService = Esp32CameraService(baseUrl: cameraBaseUrl);

    detectionService = PostureDetectionService();

    _initDetectionService();

    checkCameraConnection();

    _connectionTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => checkCameraConnection(),
    );

    startSittingTimer();

    _frameRateTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      frameRate.value = _frameCount;

      _frameCount = 0;
    });
  }

  void _checkPostureChangeNotification({
    required String newStatus,
    required int score,
  }) {
    final now = DateTime.now();

    if (_lastNotifiedPosture.isEmpty) {
      _lastNotifiedPosture = newStatus;
      return;
    }

    if (_lastNotifiedPosture == newStatus) {
      return;
    }

    if (_lastPostureNotificationTime != null &&
        now.difference(_lastPostureNotificationTime!) <
            _postureNotificationCooldown) {
      return;
    }

    final previousStatus = _lastNotifiedPosture;

    _lastNotifiedPosture = newStatus;
    _lastPostureNotificationTime = now;

    if (_postureRank(newStatus) < _postureRank(previousStatus)) {
      NotificationService.showPostureNotification(
        title: 'Posture Changed',
        body: _getPostureWarningMessage(newStatus),
      );
    }
    else if (_postureRank(newStatus) > _postureRank(previousStatus)) {
      NotificationService.showPostureNotification(
        title: 'Posture Improved',
        body: 'Great! Your posture has improved.',
      );
    }
  }

  int _postureRank(String status) {
    switch (status) {
      case 'Bad':
        return 0;
      case 'Poor':
        return 1;
      case 'Fair':
        return 2;
      case 'Good':
        return 3;
      case 'Excellent':
        return 4;
      default:
        return 2;
    }
  }

  String _getPostureWarningMessage(String status) {
    switch (status) {
      case 'Bad':
        return 'Bad posture detected. Please sit upright and correct your position.';

      case 'Poor':
        return 'Your posture is getting worse. Please adjust your sitting position.';

      case 'Fair':
        return 'Your posture needs improvement. Try sitting more upright.';

      default:
        return 'Please maintain a comfortable and upright posture.';
    }
  }

  // INITIALIZE ML KIT

  Future<void> _initDetectionService() async {
    try {
      analysisStatus.value = 'Initializing ML Kit';

      await detectionService.initialize();

      _isDetectionInitialized = true;

      mlKitReady.value = true;

      analysisStatus.value = 'ML Kit Ready';

      print('✅ [POSTURE] ML Kit initialized');
    } catch (e) {
      print('❌ [POSTURE] ML Kit init failed: $e');

      _isDetectionInitialized = false;

      mlKitReady.value = false;

      analysisStatus.value = 'ML Kit Error';

      errorMessage.value = 'ML Kit initialization failed: $e';
    }
  }

  // CAMERA CONNECTION

  Future<void> checkCameraConnection() async {
    if (isConnecting.value) {
      return;
    }

    isConnecting.value = true;

    analysisStatus.value = 'Connecting to ESP32';

    try {
      final connected = await cameraService.isConnected();

      if (connected && !isConnected.value) {
        print('✅ [ESP32] Connected');

        isConnected.value = true;

        analysisStatus.value = 'Connected';

        errorMessage.value = null;

        _startPostureAnalysis();

        lastUpdated.value = 'Just now';

        currentPosture.value = 'Ready';

        if (!_isDetectionInitialized) {
          await _initDetectionService();
        }
      } else if (!connected && isConnected.value) {
        print('❌ [ESP32] Disconnected');

        isConnected.value = false;

        _stopPostureAnalysis();

        analysisStatus.value = 'Disconnected';

        errorMessage.value = 'ESP32-CAM not reachable';

        currentPosture.value = 'Disconnected';

        postureScore.value = 0;

        neckAngle.value = 0;

        shoulderLevel.value = 0;

        headTilt.value = 0;

        distance.value = 0;

        personDetected.value = false;

        lastUpdated.value = 'Connection lost';

        history.clear();
      } else {
        isConnected.value = connected;

        if (!connected) {
          analysisStatus.value = 'Disconnected';

          errorMessage.value = 'ESP32-CAM not reachable';

          currentPosture.value = 'Disconnected';

          postureScore.value = 0;

          neckAngle.value = 0;

          shoulderLevel.value = 0;

          headTilt.value = 0;

          distance.value = 0;

          personDetected.value = false;

          lastUpdated.value = 'Connection lost';

          history.clear();
        }
      }
    } catch (e) {
      print('❌ [ESP32] Connection error: $e');

      isConnected.value = false;

      _stopPostureAnalysis();

      analysisStatus.value = 'Connection Error';

      errorMessage.value = 'Failed to connect: $e';

      currentPosture.value = 'Disconnected';

      postureScore.value = 0;

      neckAngle.value = 0;

      shoulderLevel.value = 0;

      headTilt.value = 0;

      distance.value = 0;

      personDetected.value = false;

      lastUpdated.value = 'Connection error';
    } finally {
      isConnecting.value = false;
    }
  }

  // START POSTURE ANALYSIS

  void _startPostureAnalysis() {
    _stopPostureAnalysis();

    print('🔍 [POSTURE] Starting analysis');

    analysisStatus.value = 'Analyzing';

    _analysisTimer = Timer.periodic(
      _analysisInterval,
      (_) => _captureAndAnalyze(),
    );

    _captureAndAnalyze();
  }

  // STOP POSTURE ANALYSIS

  void _stopPostureAnalysis() {
    _analysisTimer?.cancel();

    _analysisTimer = null;

    if (isConnected.value) {
      analysisStatus.value = 'Stopped';
    }
  }

  // CAPTURE + ANALYZE

  Future<void> _captureAndAnalyze() async {
    if (!isConnected.value) {
      analysisStatus.value = 'Waiting for connection';

      return;
    }

    if (isProcessing.value) {
      analysisStatus.value = 'Processing previous frame';

      return;
    }

    if (!_isDetectionInitialized) {
      analysisStatus.value = 'ML Kit not ready';

      await _initDetectionService();

      if (!_isDetectionInitialized) {
        return;
      }
    }

    isProcessing.value = true;

    analysisStatus.value = 'Capturing frame';

    try {
      // CAPTURE FRAME

      final frame = await cameraService.captureFrame();

      if (frame == null) {
        print('⚠️ [ESP32] Capture failed');

        analysisStatus.value = 'Capture Failed';

        errorMessage.value = 'ESP32 /capture returned null';

        isProcessing.value = false;

        return;
      }

      frameSize.value = frame.length;

      print(
        '📸 [ESP32] Frame: '
        '${frame.length} bytes',
      );

      // JPEG CHECK

      final isJpeg = frame.length > 2 && frame[0] == 0xFF && frame[1] == 0xD8;

      if (!isJpeg) {
        analysisStatus.value = 'Invalid JPEG';

        errorMessage.value = 'Frame is not a valid JPEG image';

        isProcessing.value = false;

        return;
      }

      currentFrame.value = frame;

      _frameCount++;

      analysisStatus.value = 'Analyzing with ML Kit';

      // ML KIT ANALYSIS

      final postureData = await detectionService.analyzeFrame(
        frame: frame,
        cameraService: cameraService,
      );

      // DEBUG DATA
      debugData.value = detectionService.debugData;

      lastAnalysisTime.value = 'Just now';

      // PERSON DETECTED
      if (postureData.isPersonDetected) {
        personDetected.value = true;

        analysisStatus.value = 'Person Detected';

        errorMessage.value = null;

        String statusToShow = postureData.status;

        // FALLBACK STATUS
        if (statusToShow == 'No Person Detected' ||
            statusToShow == 'Waiting' ||
            statusToShow == 'Unknown' ||
            statusToShow.isEmpty) {
          statusToShow = PostureData.getStatusFromScore(postureData.score);
        }

        // CORRECTED DATA
        final correctedData = PostureData(
          score: postureData.score,

          status: statusToShow,

          neckAngle: postureData.neckAngle,

          shoulderLevel: postureData.shoulderLevel,

          headTilt: postureData.headTilt,

          distance: postureData.distance,

          isAlert: postureData.isAlert,

          isPersonDetected: true,
        );

        _updatePostureData(correctedData);
      }
      // NO PERSON
      else {
        personDetected.value = false;

        analysisStatus.value = 'No Person Detected';

        errorMessage.value = 'No person in camera frame';

        if (currentPosture.value != 'No Person Detected' &&
            currentPosture.value != 'Waiting' &&
            currentPosture.value != 'Disconnected' &&
            currentPosture.value != 'Ready') {
          currentPosture.value = 'No Person Detected';

          postureScore.value = 0;

          neckAngle.value = 0;

          shoulderLevel.value = 0;

          headTilt.value = 0;

          distance.value = 0;

          _alertCountedForCurrentEpisode = false;
        }
      }

      isProcessing.value = false;
    } catch (e) {
      print('❌ [POSTURE] Error: $e');

      analysisStatus.value = 'Analysis Error';

      errorMessage.value = 'Error: $e';

      isProcessing.value = false;
    }
  }

  // UPDATE POSTURE DATA
  void _updatePostureData(PostureData data) {
    if (!data.isPersonDetected) {
      print('⚠️ [POSTURE] No person in data');

      return;
    }

    String displayStatus = data.status;

    if (displayStatus == 'Waiting' ||
        displayStatus == 'Unknown' ||
        displayStatus.isEmpty) {
      displayStatus = PostureData.getStatusFromScore(data.score);
    }

    if (data.score == 0 && displayStatus != 'Low Confidence') {
      displayStatus = 'Detected';
    }

    print(
      '📊 [POSTURE] UPDATE: '
      'Score=${data.score}, '
      'Status=$displayStatus, '
      'Person=${data.isPersonDetected}',
    );

    // MAIN POSTURE VALUES
    postureScore.value = data.score;

    currentPosture.value = displayStatus;

    lastUpdated.value = 'Just now';

    analysisStatus.value = 'Active';

    errorMessage.value = null;

    personDetected.value = true;

    // METRICS
    if (data.neckAngle != null) {
      neckAngle.value = data.neckAngle!.round();
    }

    if (data.shoulderLevel != null) {
      shoulderLevel.value = data.shoulderLevel!.round();
    }

    if (data.headTilt != null) {
      headTilt.value = data.headTilt!.round();
    }

    // DISTANCE
    if (data.distance != null && data.distance! > 0) {
      distance.value = data.distance!.round();
    }

    // ALERTS
    if (data.isAlert && !_alertCountedForCurrentEpisode) {
      _incrementAlertCount();

      _alertCountedForCurrentEpisode = true;

      print('🔔 [POSTURE] Alert counted');
    }

    if (!data.isAlert && _alertCountedForCurrentEpisode) {
      _alertCountedForCurrentEpisode = false;

      print('✅ [POSTURE] Alert episode reset');
    }
    // POSTURE CHANGE NOTIFICATION
    _checkPostureChangeNotification(
      newStatus: displayStatus,
      score: data.score,
    );

    // HISTORY
    final statusChanged = displayStatus != _lastHistoryStatus;

    if (statusChanged || _historySampleCounter >= _historySampleInterval) {
      _historySampleCounter = 0;

      addHistory(status: displayStatus, score: data.score);

      _lastHistoryStatus = displayStatus;
    } else {
      _historySampleCounter++;
    }
  }

  // LEGACY SUPPORT
  void updatePosture({
    required int score,
    required String status,
    int? neckAngleValue,
  }) {
    postureScore.value = score;

    currentPosture.value = status;

    personDetected.value = true;

    if (neckAngleValue != null) {
      neckAngle.value = neckAngleValue;
    }

    lastUpdated.value = 'Just now';

    addHistory(status: status, score: score);
  }

  void updateDistance(int value) {
    distance.value = value;
  }

  // ALERTS
  void _incrementAlertCount() {
    final today = DateTime.now().toString().substring(0, 10);

    if (_lastAlertDate != today) {
      _alertCountToday = 0;

      _lastAlertDate = today;
    }

    _alertCountToday++;

    alertsToday.value = _alertCountToday;

    print(
      '🔔 [POSTURE] Alert count: '
      '$_alertCountToday',
    );
  }

  // HISTORY
  void addHistory({required String status, required int score}) {
    final now = DateTime.now();

    final time =
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';

    history.insert(0, {'time': time, 'status': status, 'score': score});

    if (history.length > 20) {
      history.removeLast();
    }

    print(
      '📜 [POSTURE] History updated: '
      '$status ($score)',
    );
  }

  // SITTING TIMER
  void startSittingTimer() {
    _sittingTimer?.cancel();

    _sittingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _sittingSeconds++;

      sittingTime.value = _formatDuration(_sittingSeconds);
    });
  }

  String _formatDuration(int seconds) {
    final hours = seconds ~/ 3600;

    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }

    return '${minutes}m';
  }

  // CALIBRATION
  Future<void> calibratePosture() async {
    final connected = await cameraService.isConnected();

    if (!connected) {
      Get.snackbar(
        'Camera Disconnected',
        'Please connect the ESP32-CAM first.',
        snackPosition: SnackPosition.BOTTOM,
      );

      return;
    }

    if (!_isDetectionInitialized) {
      await _initDetectionService();

      if (!_isDetectionInitialized) {
        Get.snackbar(
          'Error',
          'Failed to initialize posture detection.',
          snackPosition: SnackPosition.BOTTOM,
        );

        return;
      }
    }

    Get.snackbar(
      'Calibration Ready',
      'The camera is connected. Starting posture detection...',
      snackPosition: SnackPosition.BOTTOM,
    );

    await _captureAndAnalyze();
  }

  // TIPS
  void nextTip() {
    currentTipIndex.value = (currentTipIndex.value + 1) % tips.length;
  }

  // CLEANUP
  @override
  void onClose() {
    print('🔄 [POSTURE] Cleaning up');

    _stopPostureAnalysis();

    _connectionTimer?.cancel();

    _sittingTimer?.cancel();

    _frameRateTimer?.cancel();

    detectionService.dispose();

    cameraService.dispose();

    super.onClose();
  }
}
