import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:flutter/foundation.dart';

class FaceDetectionService {
  final FaceDetector _faceDetector;

  // Assuming an average adult face width of 14 cm
  static const double _knownFaceWidthCm = 14.0;
  
  // Adjusted focal length based on typical smartphone front cameras.
  // In a real production app, this might need dynamic calibration per device.
  static const double _focalLength = 500.0;

  FaceDetectionService()
      : _faceDetector = FaceDetector(
          options: FaceDetectorOptions(
            enableContours: false,
            enableLandmarks: false,
            enableClassification: false,
            enableTracking: true,
            performanceMode: FaceDetectorMode.fast,
          ),
        );

  Future<double?> estimateDistance(CameraImage image, CameraDescription camera, InputImageRotation rotation) async {
    final inputImage = _buildInputImage(image, camera, rotation);
    if (inputImage == null) return null;

    final faces = await _faceDetector.processImage(inputImage);
    if (faces.isEmpty) return null;

    // Use the first detected face to estimate distance
    final face = faces.first;
    final double boundingBoxWidth = face.boundingBox.width;

    if (boundingBoxWidth <= 0) return null;

    // Distance = (Known Width * Focal Length) / Perceived Width in Pixels
    double distanceCm = (_knownFaceWidthCm * _focalLength) / boundingBoxWidth;
    return distanceCm;
  }

  InputImage? _buildInputImage(CameraImage image, CameraDescription camera, InputImageRotation rotation) {
    if (kIsWeb) return null; // ML Kit not supported on web

    // ignore: deprecated_member_use
    final format = InputImageFormatValue.fromRawValue(image.format.raw) ?? InputImageFormat.bgra8888;

    final allBytes = WriteBuffer();
    for (final Plane plane in image.planes) {
      allBytes.putUint8List(plane.bytes);
    }
    final bytes = allBytes.done().buffer.asUint8List();

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  void dispose() {
    _faceDetector.close();
  }
}
