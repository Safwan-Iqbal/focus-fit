// ignore_for_file: unused_field

import 'dart:typed_data';
import 'dart:math';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:google_ml_kit/google_ml_kit.dart';

import '../../../data/services/esp32_camera_service.dart';
import '../models/posture_data.dart';

class PostureDetectionService {
  PoseDetector? _detector;
  bool _isInitialized = false;
  bool _isProcessing = false;

  PostureDebugData? _debugData;

  PostureDebugData? get debugData => _debugData;

  // POSTURE WEIGHTS
  static const double _neckWeight = 0.25;
  static const double _headWeight = 0.25;
  static const double _shoulderWeight = 0.20;
  static const double _torsoWeight = 0.30;

  // CONFIDENCE
  static const double _minimumConfidence = 0.25;

  // DISTANCE
  static const double _averageShoulderWidthCm = 45.0;

  // ESP32-CAM OV2640 approximate horizontal FOV.
  static const double _cameraHorizontalFOV = 60.0;

  // Expected camera image width.
  static const double _imageWidthPixels = 640.0;

  static const double _minDistanceCm = 30.0;
  static const double _maxDistanceCm = 150.0;

  double _distanceCalibrationFactor = 0.22;

  double _smoothedDistanceCm = 0.0;

  static const double _distanceSmoothingFactor = 0.25;

  // POSTURE CALIBRATION
  bool _isCalibrated = false;

  double? _baselineNeckAngle;
  double? _baselineHeadTilt;
  double? _baselineHeadLean;
  double? _baselineShoulderLevel;
  double? _baselineTorsoAngle;

  final List<_PostureSample> _calibrationSamples = [];

  static const int _requiredCalibrationSamples = 15;


  final List<PostureData> _frameHistory = [];

  static const int _historySize = 8;

  PostureData? _lastStablePosture;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      print('[ML] Initializing pose detector...');

      final options = PoseDetectorOptions(
        mode: PoseDetectionMode.stream,
        model: PoseDetectionModel.accurate,
      );

      _detector = PoseDetector(options: options);

      _isInitialized = true;

      print('✅ [ML] Pose detector initialized');
    } catch (e) {
      print('❌ [ML] Initialization failed: $e');

      _isInitialized = false;

      rethrow;
    }
  }

  void dispose() {
    _detector?.close();

    _detector = null;

    _isInitialized = false;

    print('✅ [ML] Pose detector disposed');
  }


  Future<PostureData> analyzeFrame({
    required Uint8List frame,
    required Esp32CameraService cameraService,
  }) async {
    if (_isProcessing) {
      return _lastStablePosture ?? PostureData.empty();
    }

    if (!_isInitialized) {
      await initialize();
    }

    _isProcessing = true;

    try {
      if (!_isValidJpeg(frame)) {
        print('❌ [ML] Invalid JPEG');

        _isProcessing = false;

        return _lastStablePosture ?? PostureData.empty();
      }

      final inputImage = await _createInputImageFromJpeg(frame);

      if (inputImage == null) {
        print('❌ [ML] Could not create InputImage');

        _isProcessing = false;

        return _lastStablePosture ?? PostureData.empty();
      }

      final poses = await _detector!.processImage(inputImage);

      if (poses.isEmpty) {
        print('🔍 [ML] No person detected');

        _isProcessing = false;

        _debugData = null;

        return PostureData.noPerson();
      }

      final pose = poses.first;

      final landmarks = _extractLandmarks(pose);

      final confidence = _checkLandmarkConfidence(landmarks);

      print(
        '🎯 [ML] Landmark confidence: '
        '${(confidence * 100).toStringAsFixed(1)}%',
      );

      if (confidence < _minimumConfidence) {
        print(
          '⚠️ [ML] Low confidence '
          '${(confidence * 100).toStringAsFixed(1)}%',
        );

        _updateDebugDataForLowConfidence(
          landmarks: landmarks,
          confidence: confidence,
        );

        _isProcessing = false;

        if (_lastStablePosture != null) {
          return _lastStablePosture!;
        }

        return PostureData(
          score: 0,
          status: 'Analyzing',
          isAlert: false,
          isPersonDetected: true,
        );
      }


      final metrics = _calculatePostureMetrics(
        landmarks,
        confidence,
      );


      final distance = _estimateDistanceFromShoulders(
        landmarks,
      );


      final postureData = PostureData(
        score: metrics.score,
        status: metrics.status,
        neckAngle: metrics.neckAngle,
        shoulderLevel: metrics.shoulderLevel,
        headTilt: metrics.headTilt,
        distance: distance,
        isAlert: metrics.isAlert,
        isPersonDetected: true,
      );


      final smoothed = _applyTemporalSmoothing(
        postureData,
      );

      _isProcessing = false;

      print(
        '📊 [ML] '
        'Score=${smoothed.score} '
        'Status=${smoothed.status} '
        'Distance='
        '${smoothed.distance?.toStringAsFixed(1)}cm',
      );

      return smoothed;
    } catch (e) {
      _isProcessing = false;

      print('❌ [ML] Analysis error: $e');

      return _lastStablePosture ?? PostureData.empty();
    }
  }


  _ExtractedLandmarks _extractLandmarks(Pose pose) {
    return _ExtractedLandmarks(
      nose: pose.landmarks[PoseLandmarkType.nose],

      leftEar: pose.landmarks[PoseLandmarkType.leftEar],
      rightEar: pose.landmarks[PoseLandmarkType.rightEar],

      leftShoulder:
          pose.landmarks[PoseLandmarkType.leftShoulder],

      rightShoulder:
          pose.landmarks[PoseLandmarkType.rightShoulder],

      leftHip:
          pose.landmarks[PoseLandmarkType.leftHip],

      rightHip:
          pose.landmarks[PoseLandmarkType.rightHip],
    );
  }


  double _checkLandmarkConfidence(
    _ExtractedLandmarks landmarks,
  ) {
    final critical = [
      landmarks.nose,
      landmarks.leftEar,
      landmarks.rightEar,
      landmarks.leftShoulder,
      landmarks.rightShoulder,
    ];

    double total = 0;

    int count = 0;

    for (final landmark in critical) {
      if (landmark != null) {
        total += landmark.likelihood;
        count++;
      }
    }

    if (count == 0) {
      return 0;
    }

    return (total / count).clamp(0.0, 1.0);
  }


  _PostureMetrics _calculatePostureMetrics(
    _ExtractedLandmarks landmarks,
    double confidence,
  ) {
    final nose = landmarks.nose;

    final leftEar = landmarks.leftEar;
    final rightEar = landmarks.rightEar;

    final leftShoulder = landmarks.leftShoulder;
    final rightShoulder = landmarks.rightShoulder;


    if (nose == null ||
        leftEar == null ||
        rightEar == null ||
        leftShoulder == null ||
        rightShoulder == null) {
      return _lastMetrics ?? _defaultMetrics();
    }


    final neckAngle = _calculateNeckAngle(
      leftEar,
      rightEar,
      leftShoulder,
      rightShoulder,
    );

    final shoulderLevel = _calculateShoulderLevel(
      leftShoulder,
      rightShoulder,
    );

    final headTilt = _calculateHeadTilt(
      leftEar,
      rightEar,
    );

    final headLean = _calculateHeadLean(
      nose,
      leftShoulder,
      rightShoulder,
    );

    final torsoAngle = _calculateTorsoAngle(
      leftShoulder,
      rightShoulder,
      landmarks.leftHip,
      landmarks.rightHip,
    );

    // BASELINES

    final neckIdeal =
        _baselineNeckAngle ?? 12.0;

    final headTiltIdeal =
        _baselineHeadTilt ?? 2.0;

    final headLeanIdeal =
        _baselineHeadLean ?? 0.16;

    final shoulderIdeal =
        _baselineShoulderLevel ?? 2.0;

    final torsoIdeal =
        _baselineTorsoAngle ?? 5.0;


    final neckScore = _scoreAgainstBaseline(
      value: neckAngle,
      ideal: neckIdeal,
      excellentTolerance: 5.0,
      acceptableTolerance: 15.0,
    );

    final shoulderScore = _scoreAgainstBaseline(
      value: shoulderLevel,
      ideal: shoulderIdeal,
      excellentTolerance: 3.0,
      acceptableTolerance: 10.0,
    );

    final tiltScore = _scoreAgainstBaseline(
      value: headTilt.abs(),
      ideal: headTiltIdeal.abs(),
      excellentTolerance: 3.0,
      acceptableTolerance: 10.0,
    );

    final leanScore = _scoreAgainstBaseline(
      value: headLean,
      ideal: headLeanIdeal,
      excellentTolerance: 0.05,
      acceptableTolerance: 0.20,
    );

    final headScore =
        (tiltScore * 0.35) +
        (leanScore * 0.65);

    final torsoScore = _scoreAgainstBaseline(
      value: torsoAngle.abs(),
      ideal: torsoIdeal.abs(),
      excellentTolerance: 5.0,
      acceptableTolerance: 15.0,
    );


    _debugData = PostureDebugData(
      neckScore: neckScore,
      headScore: headScore,
      shoulderScore: shoulderScore,
      torsoScore: torsoScore,

      neckAngle: neckAngle,
      headTilt: headTilt,
      headLean: headLean,
      shoulderLevel: shoulderLevel,
      torsoAngle: torsoAngle,

      confidence: confidence,

      noseDetected:
          landmarks.nose != null,

      leftEarDetected:
          landmarks.leftEar != null,

      rightEarDetected:
          landmarks.rightEar != null,

      leftShoulderDetected:
          landmarks.leftShoulder != null,

      rightShoulderDetected:
          landmarks.rightShoulder != null,

      leftHipDetected:
          landmarks.leftHip != null,

      rightHipDetected:
          landmarks.rightHip != null,
    );

    // ========================================================
    // FINAL WEIGHTED SCORE
    // ========================================================

    final weightedScore =
        (neckScore * _neckWeight) +
        (headScore * _headWeight) +
        (shoulderScore * _shoulderWeight) +
        (torsoScore * _torsoWeight);

    final score =
        weightedScore.round().clamp(0, 100);

    final status =
        _getStatusFromScore(score);

    final isAlert = score < 60;


    print(
      '📐 [POSTURE] '
      'Neck=${neckScore.toStringAsFixed(0)} '
      'Head=${headScore.toStringAsFixed(0)} '
      'Shoulder=${shoulderScore.toStringAsFixed(0)} '
      'Torso=${torsoScore.toStringAsFixed(0)}',
    );

    print(
      '📊 [POSTURE] '
      'Final=$score '
      'NeckAngle='
      '${neckAngle.toStringAsFixed(1)}° '
      'HeadTilt='
      '${headTilt.toStringAsFixed(1)}° '
      'HeadLean='
      '${headLean.toStringAsFixed(3)} '
      'ShoulderLevel='
      '${shoulderLevel.toStringAsFixed(1)}° '
      'Torso='
      '${torsoAngle.toStringAsFixed(1)}°',
    );

    final result = _PostureMetrics(
      score: score,
      status: status,
      neckAngle: neckAngle,
      shoulderLevel: shoulderLevel,
      headTilt: headTilt,
      isAlert: isAlert,
    );

    _lastMetrics = result;

    return result;
  }

  _PostureMetrics? _lastMetrics;

  _PostureMetrics _defaultMetrics() {
    return _PostureMetrics(
      score:
          _lastStablePosture?.score ?? 0,

      status:
          _lastStablePosture?.status ?? 'Analyzing',

      neckAngle:
          _lastStablePosture?.neckAngle ?? 0,

      shoulderLevel:
          _lastStablePosture?.shoulderLevel ?? 0,

      headTilt:
          _lastStablePosture?.headTilt ?? 0,

      isAlert: false,
    );
  }


  void _updateDebugDataForLowConfidence({
    required _ExtractedLandmarks landmarks,
    required double confidence,
  }) {
    _debugData = PostureDebugData(
      neckScore: 0,
      headScore: 0,
      shoulderScore: 0,
      torsoScore: 0,

      neckAngle: 0,
      headTilt: 0,
      headLean: 0,
      shoulderLevel: 0,
      torsoAngle: 0,

      confidence: confidence,

      noseDetected:
          landmarks.nose != null,

      leftEarDetected:
          landmarks.leftEar != null,

      rightEarDetected:
          landmarks.rightEar != null,

      leftShoulderDetected:
          landmarks.leftShoulder != null,

      rightShoulderDetected:
          landmarks.rightShoulder != null,

      leftHipDetected:
          landmarks.leftHip != null,

      rightHipDetected:
          landmarks.rightHip != null,
    );
  }

  double _scoreAgainstBaseline({
    required double value,
    required double ideal,
    required double excellentTolerance,
    required double acceptableTolerance,
  }) {
    final deviation =
        (value - ideal).abs();


    if (deviation <= excellentTolerance) {
      return 100;
    }


    if (deviation <= acceptableTolerance) {
      final progress =
          (deviation - excellentTolerance) /
          (acceptableTolerance -
              excellentTolerance);

      return 100 - (progress * 15);
    }


    if (deviation <= acceptableTolerance * 1.8) {
      final progress =
          (deviation - acceptableTolerance) /
          (acceptableTolerance * 0.8);

      return 85 - (progress * 25);
    }


    final extra =
        deviation -
        (acceptableTolerance * 1.8);

    return (60 - extra * 5)
        .clamp(0, 60);
  }


  String _getStatusFromScore(int score) {
    if (score >= 90) {
      return 'Excellent';
    }

    if (score >= 80) {
      return 'Good';
    }

    if (score >= 65) {
      return 'Fair';
    }

    if (score >= 50) {
      return 'Poor';
    }

    return 'Bad';
  }


  double _calculateNeckAngle(
    PoseLandmark leftEar,
    PoseLandmark rightEar,
    PoseLandmark leftShoulder,
    PoseLandmark rightShoulder,
  ) {
    final earX =
        (leftEar.x + rightEar.x) / 2;

    final earY =
        (leftEar.y + rightEar.y) / 2;

    final shoulderX =
        (leftShoulder.x +
                rightShoulder.x) /
            2;

    final shoulderY =
        (leftShoulder.y +
                rightShoulder.y) /
            2;

    final dx =
        earX - shoulderX;

    final dy =
        earY - shoulderY;

    final angle =
        atan2(dx, -dy) *
        180 /
        pi;

    return angle.clamp(
      -50.0,
      50.0,
    );
  }


  double _calculateShoulderLevel(
    PoseLandmark leftShoulder,
    PoseLandmark rightShoulder,
  ) {
    final dx =
        (rightShoulder.x -
                leftShoulder.x)
            .abs();

    final dy =
        rightShoulder.y -
        leftShoulder.y;

    if (dx < 0.001) {
      return 0;
    }

    final angle =
        atan2(dy, dx) *
        180 /
        pi;

    return angle.abs().clamp(
      0.0,
      45.0,
    );
  }


  double _calculateHeadTilt(
    PoseLandmark leftEar,
    PoseLandmark rightEar,
  ) {
    final dx =
        (rightEar.x -
                leftEar.x)
            .abs();

    final dy =
        rightEar.y -
        leftEar.y;

    if (dx < 0.001) {
      return 0;
    }

    final angle =
        atan2(dy, dx) *
        180 /
        pi;

    return angle.clamp(
      -45.0,
      45.0,
    );
  }


  double _calculateHeadLean(
    PoseLandmark nose,
    PoseLandmark leftShoulder,
    PoseLandmark rightShoulder,
  ) {
    final shoulderX =
        (leftShoulder.x +
                rightShoulder.x) /
            2;

    final shoulderWidth =
        (rightShoulder.x -
                leftShoulder.x)
            .abs();

    if (shoulderWidth < 0.01) {
      return 0;
    }

    final horizontalOffset =
        (nose.x - shoulderX).abs();

    final normalizedLean =
        horizontalOffset /
        shoulderWidth;

    return normalizedLean.clamp(
      0.0,
      0.35,
    );
  }


  double _calculateTorsoAngle(
    PoseLandmark leftShoulder,
    PoseLandmark rightShoulder,
    PoseLandmark? leftHip,
    PoseLandmark? rightHip,
  ) {
    if (leftHip == null ||
        rightHip == null) {
      return _baselineTorsoAngle ?? 5.0;
    }

    final shoulderX =
        (leftShoulder.x +
                rightShoulder.x) /
            2;

    final shoulderY =
        (leftShoulder.y +
                rightShoulder.y) /
            2;

    final hipX =
        (leftHip.x +
                rightHip.x) /
            2;

    final hipY =
        (leftHip.y +
                rightHip.y) /
            2;

    final dx =
        shoulderX - hipX;

    final dy =
        shoulderY - hipY;

    final angle =
        atan2(dx, -dy) *
        180 /
        pi;

    return angle.clamp(
      -45.0,
      45.0,
    );
  }

  // DISTANCE
  double _estimateDistanceFromShoulders(
    _ExtractedLandmarks landmarks,
  ) {
    final left =
        landmarks.leftShoulder;

    final right =
        landmarks.rightShoulder;

    if (left == null ||
        right == null) {
      print(
        '⚠️ [DISTANCE] Shoulders not detected',
      );

      return _smoothedDistanceCm;
    }

    final dx =
        right.x - left.x;

    final dy =
        right.y - left.y;

    final shoulderWidthPixels =
        sqrt(
          dx * dx +
          dy * dy,
        );

    if (shoulderWidthPixels < 5) {
      print(
        '⚠️ [DISTANCE] Shoulder width too small: '
        '$shoulderWidthPixels',
      );

      return _smoothedDistanceCm;
    }

    // FOCAL LENGTH
    final focalLength =
        _imageWidthPixels /
        (
          2 *
          tan(
            _cameraHorizontalFOV *
            pi /
            360,
          )
        );

    // RAW DISTANCE
    double estimatedDistance =
        (
          _averageShoulderWidthCm *
          focalLength
        ) /
        shoulderWidthPixels;


    estimatedDistance *=
        _distanceCalibrationFactor;


    estimatedDistance =
        estimatedDistance.clamp(
      _minDistanceCm,
      _maxDistanceCm,
    );

    if (_smoothedDistanceCm <= 0) {
      _smoothedDistanceCm =
          estimatedDistance;
    } else {
      _smoothedDistanceCm =
          (
                _smoothedDistanceCm *
                (1 -
                    _distanceSmoothingFactor)
              ) +
              (
                estimatedDistance *
                _distanceSmoothingFactor
              );
    }

    print(
      '📏 [DISTANCE] '
      'ShoulderWidth='
      '${shoulderWidthPixels.toStringAsFixed(1)}px '
      'Estimated='
      '${estimatedDistance.toStringAsFixed(1)}cm '
      'Smoothed='
      '${_smoothedDistanceCm.toStringAsFixed(1)}cm',
    );

    return _smoothedDistanceCm;
  }

  void calibrateDistance({
    required double actualDistanceCm,
    required _ExtractedLandmarks landmarks,
  }) {
    final left =
        landmarks.leftShoulder;

    final right =
        landmarks.rightShoulder;

    if (left == null ||
        right == null) {
      print(
        '❌ [DISTANCE] Cannot calibrate: '
        'shoulders not detected',
      );

      return;
    }

    final dx =
        right.x - left.x;

    final dy =
        right.y - left.y;

    final shoulderWidthPixels =
        sqrt(
          dx * dx +
          dy * dy,
        );

    if (shoulderWidthPixels <= 5) {
      print(
        '❌ [DISTANCE] Shoulder width too small',
      );

      return;
    }

    final focalLength =
        _imageWidthPixels /
        (
          2 *
          tan(
            _cameraHorizontalFOV *
            pi /
            360,
          )
        );

    final rawDistance =
        (
          _averageShoulderWidthCm *
          focalLength
        ) /
        shoulderWidthPixels;

    _distanceCalibrationFactor =
        actualDistanceCm /
        rawDistance;

    print(
      '✅ [DISTANCE] Calibration factor: '
      '${_distanceCalibrationFactor.toStringAsFixed(3)}',
    );
  }

  // POSTURE CALIBRATION
  void startCalibration() {
    _calibrationSamples.clear();

    _isCalibrated = false;

    print(
      '🎯 [CALIBRATION] Started. '
      'Need $_requiredCalibrationSamples samples.',
    );
  }

  bool addCalibrationSample(
    _ExtractedLandmarks landmarks,
  ) {
    if (landmarks.nose == null ||
        landmarks.leftEar == null ||
        landmarks.rightEar == null ||
        landmarks.leftShoulder == null ||
        landmarks.rightShoulder == null) {
      print(
        '⚠️ [CALIBRATION] Missing landmarks',
      );

      return false;
    }

    final neck =
        _calculateNeckAngle(
      landmarks.leftEar!,
      landmarks.rightEar!,
      landmarks.leftShoulder!,
      landmarks.rightShoulder!,
    );

    final shoulder =
        _calculateShoulderLevel(
      landmarks.leftShoulder!,
      landmarks.rightShoulder!,
    );

    final tilt =
        _calculateHeadTilt(
      landmarks.leftEar!,
      landmarks.rightEar!,
    );

    final lean =
        _calculateHeadLean(
      landmarks.nose!,
      landmarks.leftShoulder!,
      landmarks.rightShoulder!,
    );

    final torso =
        _calculateTorsoAngle(
      landmarks.leftShoulder!,
      landmarks.rightShoulder!,
      landmarks.leftHip,
      landmarks.rightHip,
    );

    _calibrationSamples.add(
      _PostureSample(
        neck: neck,
        headTilt: tilt,
        headLean: lean,
        shoulder: shoulder,
        torso: torso,
      ),
    );

    print(
      '🎯 [CALIBRATION] '
      '${_calibrationSamples.length}/'
      '$_requiredCalibrationSamples',
    );

    if (_calibrationSamples.length >=
        _requiredCalibrationSamples) {
      _finishCalibration();

      return true;
    }

    return false;
  }

  void _finishCalibration() {
    if (_calibrationSamples.isEmpty) {
      return;
    }

    _baselineNeckAngle =
        _average(
      _calibrationSamples
          .map((e) => e.neck)
          .toList(),
    );

    _baselineHeadTilt =
        _average(
      _calibrationSamples
          .map((e) => e.headTilt)
          .toList(),
    );

    _baselineHeadLean =
        _average(
      _calibrationSamples
          .map((e) => e.headLean)
          .toList(),
    );

    _baselineShoulderLevel =
        _average(
      _calibrationSamples
          .map((e) => e.shoulder)
          .toList(),
    );

    _baselineTorsoAngle =
        _average(
      _calibrationSamples
          .map((e) => e.torso)
          .toList(),
    );

    _isCalibrated = true;

    print(
      '====================================',
    );

    print(
      '✅ POSTURE CALIBRATION COMPLETE',
    );

    print(
      'Neck: $_baselineNeckAngle',
    );

    print(
      'Head Tilt: $_baselineHeadTilt',
    );

    print(
      'Head Lean: $_baselineHeadLean',
    );

    print(
      'Shoulder: $_baselineShoulderLevel',
    );

    print(
      'Torso: $_baselineTorsoAngle',
    );

    print(
      '====================================',
    );
  }

  double _average(
    List<double> values,
  ) {
    if (values.isEmpty) {
      return 0;
    }

    return values.reduce(
          (a, b) => a + b,
        ) /
        values.length;
  }


  PostureData _applyTemporalSmoothing(
    PostureData data,
  ) {
    if (_frameHistory.length >=
        _historySize) {
      _frameHistory.removeAt(0);
    }

    _frameHistory.add(data);


    final previousScore =
        _lastStablePosture?.score;

    final smoothedScore =
        previousScore == null
            ? data.score
            : (
                  (previousScore * 0.65) +
                  (data.score * 0.35)
                ).round();

    final finalStatus =
        _getStatusFromScore(
      smoothedScore,
    );

    final result = PostureData(
      score: smoothedScore,

      status: finalStatus,

      neckAngle:
          data.neckAngle,

      shoulderLevel:
          data.shoulderLevel,

      headTilt:
          data.headTilt,

      distance:
          data.distance,

      isAlert:
          smoothedScore < 60,

      isPersonDetected: true,
    );

    _lastStablePosture = result;

    return result;
  }


  bool _isValidJpeg(
    Uint8List bytes,
  ) {
    if (bytes.length < 2) {
      return false;
    }

    return bytes[0] == 0xFF &&
        bytes[1] == 0xD8;
  }

  Future<InputImage?>
      _createInputImageFromJpeg(
    Uint8List bytes,
  ) async {
    File? tempFile;

    try {
      final tempDir =
          await getTemporaryDirectory();

      tempFile = File(
        '${tempDir.path}/'
        'posture_'
        '${DateTime.now().millisecondsSinceEpoch}'
        '.jpg',
      );

      await tempFile.writeAsBytes(
        bytes,
      );

      return InputImage.fromFilePath(
        tempFile.path,
      );
    } catch (e) {
      print(
        '❌ [ML] InputImage error: $e',
      );

      return null;
    } finally {
      if (tempFile != null) {
        final file = tempFile;

        Future.delayed(
          const Duration(seconds: 2),
          () async {
            try {
              if (await file.exists()) {
                await file.delete();
              }
            } catch (_) {}
          },
        );
      }
    }
  }
}


class _ExtractedLandmarks {
  final PoseLandmark? nose;

  final PoseLandmark? leftEar;
  final PoseLandmark? rightEar;

  final PoseLandmark? leftShoulder;
  final PoseLandmark? rightShoulder;

  final PoseLandmark? leftHip;
  final PoseLandmark? rightHip;

  _ExtractedLandmarks({
    this.nose,
    this.leftEar,
    this.rightEar,
    this.leftShoulder,
    this.rightShoulder,
    this.leftHip,
    this.rightHip,
  });
}


class _PostureMetrics {
  final int score;

  final String status;

  final double neckAngle;
  final double shoulderLevel;
  final double headTilt;

  final bool isAlert;

  _PostureMetrics({
    required this.score,
    required this.status,
    required this.neckAngle,
    required this.shoulderLevel,
    required this.headTilt,
    required this.isAlert,
  });
}


class _PostureSample {
  final double neck;
  final double headTilt;
  final double headLean;
  final double shoulder;
  final double torso;

  _PostureSample({
    required this.neck,
    required this.headTilt,
    required this.headLean,
    required this.shoulder,
    required this.torso,
  });
}