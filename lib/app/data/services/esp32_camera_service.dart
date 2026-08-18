import 'dart:typed_data';
import 'package:http/http.dart' as http;

class Esp32CameraService {
  final String baseUrl;

  Esp32CameraService({
    required this.baseUrl,
  });

  String get streamUrl => '$baseUrl:81/stream';

  String get captureUrl => '$baseUrl/capture';

  Future<bool> isConnected() async {
    try {
      final response = await http
          .get(Uri.parse(baseUrl))
          .timeout(const Duration(seconds: 5));

      print('[ESP32] Connection check: ${response.statusCode}');
      return response.statusCode == 200;
    } catch (e) {
      print('[ESP32] Connection check failed: $e');
      return false;
    }
  }

  Future<Uint8List?> captureFrame() async {
    try {
      final response = await http
          .get(Uri.parse(captureUrl))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        print('[ESP32] Frame captured: ${response.bodyBytes.length} bytes');
        return response.bodyBytes;
      }

      print('[ESP32] Frame capture failed: ${response.statusCode}');
      return null;
    } catch (e) {
      print('[ESP32] Frame capture error: $e');
      return null;
    }
  }

  void dispose() {
  }
}