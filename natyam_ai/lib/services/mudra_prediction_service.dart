import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/env_config.dart';

class PredictionResult {
  final bool success;
  final String message;
  final String prediction;
  final double confidence;
  final int handsDetected;

  PredictionResult({
    required this.success,
    required this.message,
    required this.prediction,
    required this.confidence,
    required this.handsDetected,
  });

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      prediction: json['prediction'] ?? '',
      confidence: (json['confidence'] ?? 0).toDouble(),
      handsDetected: json['hands_detected'] ?? 0,
    );
  }

  factory PredictionResult.error(String message) {
    return PredictionResult(
      success: false,
      message: message,
      prediction: '',
      confidence: 0,
      handsDetected: 0,
    );
  }
}

class MudraPredictionService {
  static String get _baseUrl => EnvConfig.pythonBackendUrl;

  static Future<PredictionResult> predictMudra(File imageFile) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$_baseUrl/predict'),
      );

      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      var streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
      );

      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return PredictionResult.fromJson(jsonData);
      } else {
        return PredictionResult.error('Server error: ${response.statusCode}');
      }
    } on SocketException {
      return PredictionResult.error('Unable to connect to server');
    } catch (e) {
      return PredictionResult.error('Error: ${e.toString()}');
    }
  }
}
