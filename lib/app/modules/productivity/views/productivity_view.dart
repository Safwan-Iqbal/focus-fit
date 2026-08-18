import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../profile/views/profile_view.dart';
import '../controller/productivity_controller.dart';

class ProductivityView extends GetView<ProductivityController> {
  const ProductivityView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(ProductivityController());
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              SizedBox(height: 24.h),
              _buildPomodoroCard(context),
              SizedBox(height: 16.h),
              _buildSessionsCard(context),
              SizedBox(height: 16.h),
              _buildWeeklyProgressCard(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Productivity',
                style: TextStyle(
                  fontSize: 28.sp,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSecondary,
                  letterSpacing: -0.5,
                ),
              ),
              SizedBox(height: 8.h),
              Obx(
                () => Text(
                  controller.timerState == 'running'
                      ? 'Focus time in progress...'
                      : controller.timerState == 'paused'
                      ? 'Timer paused'
                      : controller.timerState == 'completed'
                      ? 'Session complete! 🎉'
                      : 'Stay focused and track your progress',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w400,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: () {
            Get.to(ProfileView());
          },
          child: Container(
            width: 52.w,
            height: 52.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.6),
                  Theme.of(
                    context,
                  ).colorScheme.secondary.withValues(alpha: 0.6),
                ],
              ),
            ),
            child: Center(
              child: Icon(
                Icons.person,
                size: 28.w,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPomodoroCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
            Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.06),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            'Pomodoro Timer',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 16.h),
          // Timer display with progress
          Obx(
            () => Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 120.w,
                  height: 120.w,
                  child: CircularProgressIndicator(
                    value: controller.timerProgress,
                    strokeWidth: 8.w,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      controller.timerStatusColor,
                    ),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      controller.timerDisplay,
                      style: TextStyle(
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).colorScheme.onSurface,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Text(
                      controller.timerStatusText,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w400,
                        color: controller.timerStatusColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          // Timer control buttons
          Obx(
            () => Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildActionButton(
                  context,
                  controller.timerState == 'running'
                      ? 'Pause'
                      : controller.timerState == 'paused'
                      ? 'Resume'
                      : 'Start',
                  controller.timerState == 'running'
                      ? Icons.pause
                      : controller.timerState == 'paused'
                      ? Icons.play_arrow
                      : Icons.play_arrow,
                  onPressed: () {
                    if (controller.timerState == 'running') {
                      controller.pauseTimer();
                    } else {
                      controller.startTimer();
                    }
                  },
                ),
                SizedBox(width: 12.w),
                _buildActionButton(
                  context,
                  'Reset',
                  Icons.refresh,
                  onPressed: controller.resetTimer,
                  isSecondary: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon, {
    required VoidCallback onPressed,
    bool isSecondary = false,
  }) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16.w),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: isSecondary
            ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)
            : Theme.of(context).colorScheme.primary,
        side: BorderSide(
          color: isSecondary
              ? Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2)
              : Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }

  Widget _buildSessionsCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.04),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.06),
          width: 1.w,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Obx(
            () => _buildStatItem(
              context,
              controller.todaySessionsObs.value.toString(),
              'Today',
              Theme.of(context).colorScheme.primary,
            ),
          ),
          Obx(
            () => _buildStatItem(
              context,
              controller.totalSessionsObs.value.toString(),
              'Total',
              Theme.of(context).colorScheme.secondary,
            ),
          ),
          Obx(
            () => _buildStatItem(
              context,
              '${controller.completionPercentageObs.value.toStringAsFixed(0)}%',
              'Completion',
              Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String value,
    String label,
    Color color,
  ) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.w700,
            color: color,
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w400,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildWeeklyProgressCard(BuildContext context) {
    final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.04),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
        border: Border.all(
          color: Theme.of(
            context,
          ).colorScheme.onSurface.withValues(alpha: 0.06),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Progress',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 16.h),
          // Using Obx with a builder that rebuilds when weeklyProgress changes
          Obx(() {
            // Get the latest progress map
            final progressMap = controller.weeklyProgress;

            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: dayNames.map((day) {
                // Get progress value safely
                final progress = progressMap[day] ?? 0.0;
                return _buildDayBar(context, day, progress);
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDayBar(BuildContext context, String day, double value) {
    return Column(
      children: [
        Container(
          width: 12.w,
          height: 60.h,
          decoration: BoxDecoration(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOutCubic,
                width: 12.w,
                height: 60.h * value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Theme.of(context).colorScheme.primary,
                      Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.4),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(6.r),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          day,
          style: TextStyle(
            fontSize: 11.sp,
            fontWeight: FontWeight.w400,
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}
