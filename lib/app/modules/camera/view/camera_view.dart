import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mjpeg_stream/mjpeg_stream.dart';

class CameraView extends StatelessWidget {
  const CameraView({super.key});

  static const String streamUrl = 'http://10.168.141.140:81/stream';

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.red,
      height: 400.h,
      child: Center(
        child: MJPEGStreamScreen(
          showLiveIcon: true,
          streamUrl: streamUrl,
          width: double.infinity,
          height: double.infinity,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
