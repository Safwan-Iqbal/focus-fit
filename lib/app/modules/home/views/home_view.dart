import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PersistentTabView(
        context,
        controller: controller.tabController,
        screens: controller.screens,
        items: controller.navItems,
        handleAndroidBackButtonPress: true,
        resizeToAvoidBottomInset: true,
        stateManagement: true,
        hideNavigationBarWhenKeyboardAppears: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        decoration: NavBarDecoration(
          borderRadius: BorderRadius.circular(16.r),
          colorBehindNavBar: Theme.of(context).colorScheme.surface,
        ),
        navBarStyle: NavBarStyle.style6,
        padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 0.h),
      ),
    );
  }
}
