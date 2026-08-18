import 'package:get/get.dart';
import '../../../data/repositories/user_repository.dart';
import '../../../routes/app_pages.dart';

class SplashController extends GetxController {
  final UserRepository _userRepository = UserRepository();

  @override
  void onInit() {
    super.onInit();
    _navigateToNextScreen();
  }

  void _navigateToNextScreen() async {
    await Future.delayed(const Duration(milliseconds: 2000));
    
    if (_userRepository.isLoggedIn()) {
      Get.offAllNamed(Routes.HOME);
    } else {
      Get.offAllNamed(Routes.LOGIN);
    }
  }
}