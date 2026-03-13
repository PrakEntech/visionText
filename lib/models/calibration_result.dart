class CalibrationResult {
  final double viewingDistanceCm;
  final double minReadableFontSize;
  final double textScaleFactor;

  CalibrationResult({
    required this.viewingDistanceCm,
    required this.minReadableFontSize,
    required this.textScaleFactor,
  });

  Map<String, dynamic> toJson() {
    return {
      'viewingDistanceCm': viewingDistanceCm,
      'minReadableFontSize': minReadableFontSize,
      'textScaleFactor': textScaleFactor,
    };
  }

  factory CalibrationResult.fromJson(Map<String, dynamic> json) {
    return CalibrationResult(
      viewingDistanceCm: (json['viewingDistanceCm'] as num).toDouble(),
      minReadableFontSize: (json['minReadableFontSize'] as num).toDouble(),
      textScaleFactor: (json['textScaleFactor'] as num).toDouble(),
    );
  }
}
