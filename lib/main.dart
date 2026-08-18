import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:focus_fit/app/constants/theme.dart';
import 'package:focus_fit/app/routes/app_pages.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/data/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GetStorage.init();

  await NotificationService.initialize();

  runApp(const FocusFitApp());
}

class FocusFitApp extends StatelessWidget {
  const FocusFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(480, 800),
      builder: (context, child) => GetMaterialApp(
        title: "Focus Fit",
        debugShowCheckedModeBanner: false,
        initialRoute: AppPages.intial,
        getPages: AppPages.routes,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
      ),
    );
  }
}
