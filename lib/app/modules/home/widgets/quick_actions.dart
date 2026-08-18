import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../controllers/home_controller.dart';

class QuickActions extends StatelessWidget {
  final List<Map<String, String>> actions;
  final HomeController controller;

  const QuickActions({
    super.key,
    required this.actions,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: actions.map((action) {
              return Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: _buildActionCard(context, action),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard(BuildContext context, Map<String, String> action) {
    final label = action['label'] ?? '';
    final icon = action['icon'] ?? '';

    return GestureDetector(
      onTap: () => controller.handleQuickAction(label),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withOpacity(0.04),
              blurRadius: 10.r,
              offset: Offset(0, 4.h),
            ),
          ],
          border: Border.all(
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withOpacity(0.06),
            width: 1.w,
          ),
        ),
        child: Row(
          children: [
            Text(
              icon,
              style: TextStyle(fontSize: 20.sp),
            ),
            SizedBox(width: 10.w),
            Text(
              label == 'Start Focus' && controller.liveStatus == 'Focusing'
                  ? 'Pause Focus'
                  : label == 'Start Focus' && controller.liveStatus == 'Paused'
                      ? 'Resume Focus'
                      : label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}