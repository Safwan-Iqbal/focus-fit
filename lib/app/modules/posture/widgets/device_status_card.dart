// ignore_for_file: unused_local_variable

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/posture_controller.dart';
import '../views/posture_analysis_view.dart';

class DeviceStatusCard extends GetView<PostureController> {
  const DeviceStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Icon(
                Icons.devices_rounded,
                size: 18.sp,
                color: Theme.of(context).colorScheme.primary,
              ),
              SizedBox(width: 8.w),
              Text(
                'Device Status',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Obx(() {
                final status = controller.analysisStatus.value;
                final isError =
                    status.contains('Error') ||
                    status.contains('Failed') ||
                    status == 'Disconnected';
                final isWarning =
                    status == 'No Person Detected' ||
                    status == 'Waiting for connection';
                final isSuccess =
                    status == 'Active' ||
                    status == 'Person Detected' ||
                    status == 'Connected';

                Color dotColor;
                if (isError) {
                  dotColor = Colors.red;
                } else if (isWarning) {
                  dotColor = Colors.orange;
                } else if (isSuccess) {
                  dotColor = Colors.green;
                } else {
                  dotColor = Colors.grey;
                }

                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8.w,
                      height: 8.h,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor,
                      ),
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      _getStatusDisplay(controller.analysisStatus.value),
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
          SizedBox(height: 12.h),
          // Status Grid
          Obx(() {
            return Wrap(
              spacing: 8.w,
              runSpacing: 8.h,
              children: [
                _buildStatusItem(
                  context,
                  'ESP32',
                  controller.isConnected.value ? 'Connected' : 'Disconnected',
                  controller.isConnected.value ? Colors.green : Colors.red,
                ),
                _buildStatusItem(
                  context,
                  'ML Kit',
                  controller.mlKitReady.value ? 'Ready' : 'Not Ready',
                  controller.mlKitReady.value ? Colors.green : Colors.red,
                ),
                _buildStatusItem(
                  context,
                  'Person',
                  controller.personDetected.value ? 'Detected' : 'None',
                  controller.personDetected.value
                      ? Colors.green
                      : Colors.orange,
                ),
                _buildStatusItem(
                  context,
                  'Frame Size',
                  controller.frameSize.value > 0
                      ? '${(controller.frameSize.value / 1024).toStringAsFixed(1)} KB'
                      : '--',
                  controller.frameSize.value > 0 ? Colors.green : Colors.grey,
                ),
                _buildStatusItem(
                  context,
                  'JPEG',
                  controller.frameSize.value > 0 ? 'Valid' : '--',
                  controller.frameSize.value > 0 ? Colors.green : Colors.grey,
                ),
                SizedBox(
                  height: 20.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    onPressed: () {
                      Get.to(() => PostureAnalysisView());
                    },
                    child: Text(
                      'Analysis Data',
                      style: TextStyle(fontSize: 12.sp),
                    ),
                  ),
                ),
              ],
            );
          }),

          SizedBox(height: 8.h),

          // Last Analysis Time
          Obx(() {
            final lastTime = controller.lastAnalysisTime.value;
            final status = controller.analysisStatus.value;
            final hasError = controller.errorMessage.value != null;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 14.sp,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      'Last analysis: $lastTime',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
                if (hasError) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(
                        color: Colors.red.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 14.sp,
                          color: Colors.red,
                        ),
                        SizedBox(width: 6.w),
                        Expanded(
                          child: Text(
                            controller.errorMessage.value ?? 'Unknown error',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.red.shade700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }

  String _getStatusDisplay(String status) {
    if (status == 'Active') return 'Active ✅';
    if (status == 'Person Detected') return 'Person Detected ✅';
    if (status == 'Connected') return 'Connected ✅';
    if (status == 'ML Kit Ready') return 'ML Ready ✅';
    if (status == 'Analyzing') return 'Analyzing... 🔄';
    if (status == 'Capturing frame') return 'Capturing... 📸';
    if (status == 'Analyzing with ML Kit') return 'Processing... 🧠';
    if (status == 'Processing previous frame') return 'Processing... ⏳';
    if (status == 'No Person Detected') return 'No Person ⚠️';
    if (status == 'Waiting for connection') return 'Waiting... ⏳';
    if (status == 'Disconnected') return 'Disconnected ❌';
    if (status == 'Capture Failed') return 'Capture Failed ❌';
    if (status == 'Analysis Error') return 'Analysis Error ❌';
    if (status == 'ML Kit Error') return 'ML Kit Error ❌';
    if (status == 'Connection Error') return 'Connection Error ❌';
    if (status == 'Initializing') return 'Initializing... 🔄';
    if (status == 'Initializing ML Kit') return 'Loading ML... 🔄';
    if (status == 'Stopped') return 'Stopped ⏹️';
    return status;
  }

  Widget _buildStatusItem(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6.w,
            height: 6.h,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          SizedBox(width: 4.w),
          Text(
            '$label: $value',
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
