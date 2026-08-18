// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class PostureDebugPanel extends StatelessWidget {
  final int score;
  final String status;

  final double? neckScore;
  final double? headScore;
  final double? shoulderScore;
  final double? torsoScore;

  final double? neckAngle;
  final double? headTilt;
  final double? headLean;
  final double? shoulderLevel;
  final double? torsoAngle;

  final double? distance;
  final double? confidence;

  final bool noseDetected;
  final bool leftEarDetected;
  final bool rightEarDetected;
  final bool leftShoulderDetected;
  final bool rightShoulderDetected;
  final bool leftHipDetected;
  final bool rightHipDetected;

  const PostureDebugPanel({
    super.key,
    required this.score,
    required this.status,
    this.neckScore,
    this.headScore,
    this.shoulderScore,
    this.torsoScore,
    this.neckAngle,
    this.headTilt,
    this.headLean,
    this.shoulderLevel,
    this.torsoAngle,
    this.distance,
    this.confidence,
    this.noseDetected = false,
    this.leftEarDetected = false,
    this.rightEarDetected = false,
    this.leftShoulderDetected = false,
    this.rightShoulderDetected = false,
    this.leftHipDetected = false,
    this.rightHipDetected = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.colorScheme.outline.withOpacity(0.15),
        ),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 4),
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            context,
            'Posture Analysis',
            Icons.analytics_outlined,
          ),

          const SizedBox(height: 16),

          _buildScoreHeader(context),

          const SizedBox(height: 20),

          _buildMetricScores(context),

          const SizedBox(height: 20),

          _sectionTitle(
            context,
            'Raw Measurements',
            Icons.straighten,
          ),

          const SizedBox(height: 12),

          _buildMeasurements(context),

          const SizedBox(height: 20),

          _sectionTitle(
            context,
            'Camera / Detection',
            Icons.camera_alt_outlined,
          ),

          const SizedBox(height: 12),

          _buildCameraInfo(context),

          const SizedBox(height: 20),

          _sectionTitle(
            context,
            'Landmark Detection',
            Icons.accessibility_new,
          ),

          const SizedBox(height: 12),

          _buildLandmarks(context),
        ],
      ),
    );
  }

  Widget _sectionTitle(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildScoreHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: _scoreColor(score),
              width: 6,
            ),
          ),
          child: Center(
            child: Text(
              '$score%',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: _scoreColor(score),
              ),
            ),
          ),
        ),

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                status,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _scoreDescription(score),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricScores(BuildContext context) {
    return Column(
      children: [
        _scoreRow(
          context,
          'Neck',
          neckScore,
        ),
        _scoreRow(
          context,
          'Head',
          headScore,
        ),
        _scoreRow(
          context,
          'Shoulders',
          shoulderScore,
        ),
        _scoreRow(
          context,
          'Torso',
          torsoScore,
        ),
      ],
    );
  }

  Widget _scoreRow(
    BuildContext context,
    String title,
    double? value,
  ) {
    final displayValue = value?.round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                minHeight: 8,
                value: value == null
                    ? 0
                    : (value / 100).clamp(0.0, 1.0),
              ),
            ),
          ),

          const SizedBox(width: 10),

          SizedBox(
            width: 42,
            child: Text(
              displayValue == null
                  ? '--'
                  : '$displayValue%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurements(BuildContext context) {
    return Column(
      children: [
        _measurementRow(
          context,
          'Neck Angle',
          neckAngle,
          '°',
        ),
        _measurementRow(
          context,
          'Head Tilt',
          headTilt,
          '°',
        ),
        _measurementRow(
          context,
          'Head Lean',
          headLean,
          '',
          decimals: 3,
        ),
        _measurementRow(
          context,
          'Shoulder Level',
          shoulderLevel,
          '°',
        ),
        _measurementRow(
          context,
          'Torso Angle',
          torsoAngle,
          '°',
        ),
      ],
    );
  }

  Widget _measurementRow(
    BuildContext context,
    String title,
    double? value,
    String unit, {
    int decimals = 1,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .surfaceContainerHighest
            .withOpacity(0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(title),
          ),
          Text(
            value == null
                ? '--'
                : '${value.toStringAsFixed(decimals)}$unit',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraInfo(BuildContext context) {
    return Column(
      children: [
        _infoRow(
          context,
          'Distance',
          distance == null
              ? '--'
              : '${distance!.round()} cm',
        ),
        _infoRow(
          context,
          'Confidence',
          confidence == null
              ? '--'
              : '${(confidence! * 100).round()}%',
        ),
      ],
    );
  }

  Widget _infoRow(
    BuildContext context,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(title),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLandmarks(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _landmarkChip('Nose', noseDetected),
        _landmarkChip('Left Ear', leftEarDetected),
        _landmarkChip('Right Ear', rightEarDetected),
        _landmarkChip(
          'Left Shoulder',
          leftShoulderDetected,
        ),
        _landmarkChip(
          'Right Shoulder',
          rightShoulderDetected,
        ),
        _landmarkChip('Left Hip', leftHipDetected),
        _landmarkChip('Right Hip', rightHipDetected),
      ],
    );
  }

  Widget _landmarkChip(
    String name,
    bool detected,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: detected
            ? Colors.green.withOpacity(0.10)
            : Colors.red.withOpacity(0.10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            detected
                ? Icons.check_circle
                : Icons.cancel,
            size: 15,
            color: detected
                ? Colors.green
                : Colors.red,
          ),
          const SizedBox(width: 5),
          Text(name),
        ],
      ),
    );
  }

  Color _scoreColor(int value) {
    if (value >= 85) {
      return Colors.green;
    }

    if (value >= 65) {
      return Colors.orange;
    }

    return Colors.red;
  }

  String _scoreDescription(int value) {
    if (value >= 90) {
      return 'Excellent posture';
    }

    if (value >= 80) {
      return 'Good posture';
    }

    if (value >= 65) {
      return 'Some alignment issues detected';
    }

    if (value >= 50) {
      return 'Posture needs improvement';
    }

    return 'Poor posture';
  }
}