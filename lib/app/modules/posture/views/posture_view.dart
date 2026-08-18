import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/posture_controller.dart';
import '../widgets/posture_header.dart';
import '../widgets/posture_hero_card.dart';
import '../widgets/live_metrics_grid.dart';
import '../widgets/posture_timeline.dart';
import '../widgets/healthy_tips_card.dart';
import '../widgets/calibration_button.dart';
import '../widgets/connection_status.dart';
import '../widgets/camera_preview.dart';
import '../widgets/device_status_card.dart';

class PostureView extends GetView<PostureController> {
  const PostureView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<PostureController>()) {
      Get.put(PostureController());
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              const PostureHeader(),
              SizedBox(height: 24.h),
              // CONNECTION STATUS
              const ConnectionStatus(),
              SizedBox(height: 16.h),
              // HERO CARD
              const PostureHeroCard(),
              SizedBox(height: 24.h),
              // LIVE METRICS
              const LiveMetricsGrid(),
              SizedBox(height: 24.h),
              // DEVICE STATUS
              const DeviceStatusCard(),
              SizedBox(height: 16.h),
              // CAMERA PREVIEW
              const CameraPreview(),
              SizedBox(height: 16.h),
              // POSTURE TIMELINE
              const PostureTimeline(),
              SizedBox(height: 24.h),
              // HEALTHY TIPS
              const HealthyTipsCard(),
              SizedBox(height: 24.h),
              // CALIBRATION
              const CalibrationButton(),
              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}
