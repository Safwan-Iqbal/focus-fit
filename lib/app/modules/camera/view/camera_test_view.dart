import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CameraTestView extends StatelessWidget {
  const CameraTestView({super.key});

  static const String captureUrl = 'http://10.168.141.140/capture';

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.red,
      height: 400.h,
      child: Center(
        child: Image.network(
          captureUrl,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.camera_alt_outlined, size: 60),
                const SizedBox(height: 16),
                const Text(
                  'Camera connection failed, Error: ',
                  style: TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 8),
                Text(error.toString(), textAlign: TextAlign.center, style: TextStyle(color: Colors.black)),
              ],
            );
          },
        ),
      ),
    );
  }
}
