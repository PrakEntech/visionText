import 'package:flutter/foundation.dart';
import 'package:camera/camera.dart';
import '../services/camera_service.dart';
import '../services/face_detection_service.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';

class DistanceCalibrationViewModel extends ChangeNotifier {
  final CameraService cameraService;
  final FaceDetectionService faceDetectionService;

  bool isCapturing = false;
  double? _currentDistanceCm;
  final List<double> _recentDistances = [];
  
  bool _isProcessingFrame = false;

  DistanceCalibrationViewModel(this.cameraService, this.faceDetectionService);

  double? get currentDistanceCm => _currentDistanceCm;
  
  // Consider distance stable if we have consistently read ~same distance
  bool get isStable {
    if (_recentDistances.length < 5) return false;
    final maxDist = _recentDistances.reduce((a, b) => a > b ? a : b);
    final minDist = _recentDistances.reduce((a, b) => a < b ? a : b);
    return (maxDist - minDist) < 5.0; // Within 5cm variance
  }

  Future<void> startCapture() async {
    isCapturing = true;
    notifyListeners();

    if (cameraService.controller != null && cameraService.controller!.value.isInitialized) {
      if (!cameraService.controller!.value.isStreamingImages) {
        cameraService.controller!.startImageStream((CameraImage image) {
          if (_isProcessingFrame) return;
          _isProcessingFrame = true;
          _processFrame(image);
        });
      }
      notifyListeners();
      return;
    }

    final success = await cameraService.initCamera();
    if (success && cameraService.controller != null) {
      cameraService.controller!.startImageStream((CameraImage image) {
        if (_isProcessingFrame) return;
        _isProcessingFrame = true;
        _processFrame(image);
      });
      notifyListeners();
    } else {
      isCapturing = false;
      notifyListeners();
    }
  }

  Future<void> _processFrame(CameraImage image) async {
    try {
      if (cameraService.controller == null) return;
      
      final description = cameraService.controller!.description;
      // Map Flutter's rotation value to ML Kit's InputImageRotation
      final rotation = InputImageRotationValue.fromRawValue(description.sensorOrientation) 
          ?? InputImageRotation.rotation90deg;

      final distance = await faceDetectionService.estimateDistance(
        image, 
        description,
        rotation,
      );

      if (distance != null) {
        _recentDistances.add(distance);
        if (_recentDistances.length > 10) {
          _recentDistances.removeAt(0);
        }
        
        // Use average of recent distances for stability
        _currentDistanceCm = _recentDistances.reduce((a, b) => a + b) / _recentDistances.length;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Error processing frame: $e");
    } finally {
      _isProcessingFrame = false;
    }
  }

  void stopCapture() {
    isCapturing = false;
    if (cameraService.controller?.value.isStreamingImages ?? false) {
      cameraService.controller?.stopImageStream();
    }
    cameraService.dispose();
    faceDetectionService.dispose();
    notifyListeners();
  }

  @override
  void dispose() {
    stopCapture();
    super.dispose();
  }
}
