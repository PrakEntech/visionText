import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';

class CameraService {
  CameraController? _controller;
  List<CameraDescription> _cameras = [];

  CameraController? get controller => _controller;

  Future<bool> initCamera() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) return false;

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return false;

      // Try to find the front-facing camera
      CameraDescription? frontCamera;
      for (final cam in _cameras) {
        if (cam.lensDirection == CameraLensDirection.front) {
          frontCamera = cam;
          break;
        }
      }
      
      final selectedCamera = frontCamera ?? _cameras.first;

      _controller = CameraController(
        selectedCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: kIsWeb 
            ? ImageFormatGroup.jpeg 
            : ImageFormatGroup.yuv420,
      );

      await _controller!.initialize();
      return true;
    } catch (e) {
      debugPrint("Camera initialization error: $e");
      return false;
    }
  }

  void dispose() {
    _controller?.dispose();
    _controller = null;
  }
}
