import 'dart:io';

class DetectedMudraPhoto {
  final File photoFile;
  final String mudraName;
  final double confidence;
  final DateTime captureTime;

  DetectedMudraPhoto({
    required this.photoFile,
    required this.mudraName,
    required this.confidence,
    required this.captureTime,
  });
}
