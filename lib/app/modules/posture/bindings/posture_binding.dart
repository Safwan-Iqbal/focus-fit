import 'package:get/get.dart';

import '../controllers/posture_controller.dart';

class PostureBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<PostureController>(
      () => PostureController(),
    );
  }
}
