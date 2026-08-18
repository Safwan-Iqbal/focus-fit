import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mjpeg_stream/mjpeg_stream.dart';
import '../controllers/posture_controller.dart';

class CameraPreview extends GetView<PostureController> {
  const CameraPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() => Column(
          children: [
            _buildHeader(context),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 300),
              crossFadeState: controller.isCollapsed.value
                  ? CrossFadeState.showFirst
                  : CrossFadeState.showSecond,
              firstChild: SizedBox(
                height: 50.h,
                child: Center(
                  child: Text(
                    'Camera preview collapsed',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                ),
              ),
              secondChild: Container(
                width: double.infinity,
                height: controller.isCollapsed.value ? 0 : 200.h,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
                    width: 1.w,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: Obx(() {
                    if (controller.isConnected.value) {
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          // MJPEG Stream 
                          MJPEGStreamScreen(
                            showLiveIcon: true,
                            streamUrl: '${controller.cameraService.baseUrl}:81/stream',
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            showLogs: true,
                            watermarkText: "FocusFit",
                          ),
                          Positioned(
                            top: 8.h,
                            right: 8.w,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.6),
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Obx(
                                () => Text(
                                  '${controller.frameRate.value} FPS',
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    }

                    return _buildPlaceholder(context);
                  }),
                ),
              ),
            ),
          ],
        ));
  }

  Widget _buildHeader(BuildContext context) {
    return GestureDetector(
      onTap: () => controller.toggleCollapse(),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(16.r),
          ),
          border: Border(
            bottom: BorderSide(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.1),
              width: 1.w,
            ),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.videocam_rounded,
              size: 20.sp,
              color: controller.isConnected.value
                  ? Colors.green
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                'Camera Preview',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            Obx(() => Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: controller.isConnected.value
                    ? Colors.green.withValues(alpha: 0.2)
                    : Theme.of(context).colorScheme.error.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Text(
                controller.isConnected.value ? 'Live' : 'Offline',
                style: TextStyle(
                  fontSize: 10.sp,
                  color: controller.isConnected.value ? Colors.green : Theme.of(context).colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )),
            SizedBox(width: 8.w),
            Obx(() => Icon(
              controller.isCollapsed.value
                  ? Icons.keyboard_arrow_down_rounded
                  : Icons.keyboard_arrow_up_rounded,
              size: 24.sp,
              color: Theme.of(context).colorScheme.onSurface,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surface,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (controller.isConnecting.value)
              SizedBox(
                width: 32.w,
                height: 32.h,
                child: CircularProgressIndicator(
                  strokeWidth: 2.w,
                  color: Theme.of(context).colorScheme.primary,
                ),
              )
            else
              Icon(
                Icons.videocam_off_rounded,
                size: 40.sp,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.3),
              ),
            SizedBox(height: 8.h),
            Text(
              controller.isConnecting.value
                  ? 'Connecting...'
                  : 'Camera disconnected',
              style: TextStyle(
                fontSize: 13.sp,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            if (!controller.isConnected.value) ...[
              SizedBox(height: 8.h),
              GestureDetector(
                onTap: () => controller.checkCameraConnection(),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  child: Text(
                    'Reconnect',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

 
}