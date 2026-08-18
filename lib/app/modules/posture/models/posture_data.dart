class PostureData {
  final int score; 
  final String status; 
  final double? neckAngle; 
  final double? shoulderLevel; 
  final double? headTilt; 
  final double? distance; 
  final bool isAlert;
  final bool isPersonDetected; 

  PostureData({
    required this.score,
    required this.status,
    this.neckAngle,
    this.shoulderLevel,
    this.headTilt,
    this.distance,
    this.isAlert = false,
    this.isPersonDetected = true,
  });

  static String getStatusFromScore(int score) {
    if (score >= 85) return 'Excellent';
    if (score >= 70) return 'Good';
    if (score >= 50) return 'Fair';
    return 'Poor';
  }

  static const int alertThreshold = 50;
  static const int alertConsecutiveFrames = 5; 

  String get emoji {
    if (!isPersonDetected) return '🤖';
    if (score >= 85) return '😊';
    if (score >= 70) return '🙂';
    if (score >= 50) return '🤔';
    return '😟';
  }

  factory PostureData.empty() {
    return PostureData(
      score: 0,
      status: 'Waiting',
      isAlert: false,
      isPersonDetected: false,
    );
  }

  factory PostureData.noPerson() {
    return PostureData(
      score: 0,
      status: 'No Person Detected',
      isAlert: false,
      isPersonDetected: false,
    );
  }

  factory PostureData.fromJson(Map<String, dynamic> json) {
    return PostureData(
      score: json['score'] ?? 0,
      status: json['status'] ?? 'Unknown',
      neckAngle: json['neckAngle']?.toDouble(),
      shoulderLevel: json['shoulderLevel']?.toDouble(),
      headTilt: json['headTilt']?.toDouble(),
      distance: json['distance']?.toDouble(),
      isAlert: json['isAlert'] ?? false,
      isPersonDetected: json['isPersonDetected'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'status': status,
      'neckAngle': neckAngle,
      'shoulderLevel': shoulderLevel,
      'headTilt': headTilt,
      'distance': distance,
      'isAlert': isAlert,
      'isPersonDetected': isPersonDetected,
    };
  }
}


class PostureDebugData {
  final double neckScore;
  final double headScore;
  final double shoulderScore;
  final double torsoScore;

  final double neckAngle;
  final double headTilt;
  final double headLean;
  final double shoulderLevel;
  final double torsoAngle;

  final double confidence;

  final bool noseDetected;
  final bool leftEarDetected;
  final bool rightEarDetected;
  final bool leftShoulderDetected;
  final bool rightShoulderDetected;
  final bool leftHipDetected;
  final bool rightHipDetected;

  const PostureDebugData({
    required this.neckScore,
    required this.headScore,
    required this.shoulderScore,
    required this.torsoScore,
    required this.neckAngle,
    required this.headTilt,
    required this.headLean,
    required this.shoulderLevel,
    required this.torsoAngle,
    required this.confidence,
    required this.noseDetected,
    required this.leftEarDetected,
    required this.rightEarDetected,
    required this.leftShoulderDetected,
    required this.rightShoulderDetected,
    required this.leftHipDetected,
    required this.rightHipDetected,
  });
}