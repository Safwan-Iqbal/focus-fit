import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/posture_controller.dart';
import '../widgets/posture_debug_view.dart';

class PostureAnalysisView extends GetView<PostureController> {
  const PostureAnalysisView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!Get.isRegistered<PostureController>()) {
      Get.put(PostureController());
    }

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(title: const Text('Posture Analysis')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(() {
                final debug = controller.debugData.value;

                return PostureDebugPanel(
                  score: controller.postureScore.value,

                  status: 'N/A',

                  neckScore: debug?.neckScore,

                  headScore: debug?.headScore,

                  shoulderScore: debug?.shoulderScore,

                  torsoScore: debug?.torsoScore,

                  neckAngle: debug?.neckAngle,

                  headTilt: debug?.headTilt,

                  headLean: debug?.headLean,

                  shoulderLevel: debug?.shoulderLevel,

                  torsoAngle: debug?.torsoAngle,

                  distance: controller.distance.value.toDouble(),

                  confidence: debug?.confidence,

                  noseDetected: debug?.noseDetected ?? false,

                  leftEarDetected: debug?.leftEarDetected ?? false,

                  rightEarDetected: debug?.rightEarDetected ?? false,

                  leftShoulderDetected: debug?.leftShoulderDetected ?? false,

                  rightShoulderDetected: debug?.rightShoulderDetected ?? false,

                  leftHipDetected: debug?.leftHipDetected ?? false,

                  rightHipDetected: debug?.rightHipDetected ?? false,
                );
              }),

              SizedBox(height: 16.h),
            ],
          ),
        ),
      ),
    );
  }
}
