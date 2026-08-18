// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StatusGrid extends StatelessWidget {
  final String posture;
  final String eyeDistance;
  final String focusSessions;
  final String breaksTaken;

  const StatusGrid({
    super.key,
    required this.posture,
    required this.eyeDistance,
    required this.focusSessions,
    required this.breaksTaken,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12.w,
      mainAxisSpacing: 12.h,
      mainAxisExtent: 100.h,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.2,
      children: [
        _buildStatusCard(
          context,
          'Posture',
          posture,
          Icons.accessibility_new_outlined,
        ),
        _buildStatusCard(
          context,
          'Eye Distance',
          eyeDistance,
          Icons.remove_red_eye_outlined,
        ),
        _buildStatusCard(
          context,
          'Focus Sessions',
          focusSessions,
          Icons.timer_outlined,
        ),
        _buildStatusCard(
          context,
          'Breaks Taken',
          breaksTaken,
          Icons.free_breakfast_outlined,
        ),
      ],
    );
  }

  Widget _buildStatusCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.04),
            blurRadius: 10.r,
            offset: Offset(0, 4.h),
          ),
        ],
        border: Border.all(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.06),
          width: 1.w,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 22.w,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.6),
          ),
          SizedBox(height: 10.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.onSurface,
              letterSpacing: -0.3,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w400,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}
