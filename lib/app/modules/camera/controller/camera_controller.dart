import 'dart:async';
import 'package:get/get.dart';

import '../../../data/services/esp32_camera_service.dart';

class FocusFitCameraController extends GetxController {
  late final Esp32CameraService cameraService;

  final isConnected = false.obs;

  final posture = 'Unknown'.obs;

  Timer? _connectionTimer;

  @override
  void onInit() {
    super.onInit();

    cameraService = Esp32CameraService(
      baseUrl: 'http://10.168.141.140',
    );

    checkConnection();

    _connectionTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => checkConnection(),
    );
  }

  Future<void> checkConnection() async {
    isConnected.value = await cameraService.isConnected();
  }

  @override
  void onClose() {
    _connectionTimer?.cancel();
    super.onClose();
  }
}