import 'package:flutter/foundation.dart';
import '../models/calibration_result.dart';
import '../services/storage_service.dart';

class ResultViewModel extends ChangeNotifier {
  final StorageService storageService;
  
  CalibrationResult? _latestResult;
  bool isSaving = false;

  ResultViewModel(this.storageService);

  CalibrationResult? get latestResult => _latestResult;

  void computeAndSave(double distanceCm, double minReadableFontSize) async {
    isSaving = true;
    notifyListeners();

    // Standard assumed reading distance is usually around 40cm.
    // If the user reads at 80cm, their required font size is effectively halved
    // if we bring the device to 40cm.
    const double referenceDistCm = 40.0;
    
    // The font size they need if held at the typical 40cm distance.
    double normalizedFontSize = minReadableFontSize * (referenceDistCm / distanceCm);

    // Default Flutter body text size is 14.0.
    // We compute a scale factor compared to this baseline.
    double computedScale = normalizedFontSize / 14.0;
    
    // Clamp the scale factor to reasonable bounds
    double scaleFactor = computedScale.clamp(1.0, 2.5);

    _latestResult = CalibrationResult(
      viewingDistanceCm: distanceCm,
      minReadableFontSize: minReadableFontSize,
      textScaleFactor: scaleFactor,
    );

    await storageService.saveResult(_latestResult!);

    isSaving = false;
    notifyListeners();
  }

  Future<void> loadSavedResult() async {
    _latestResult = await storageService.loadResult();
    notifyListeners();
  }
}
