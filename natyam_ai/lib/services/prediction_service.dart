import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/prediction_response.dart';
import '../config/env_config.dart';

class PredictionService {
  static String get baseUrl => EnvConfig.pythonBackendUrl;

  static Future<PredictionResponse> predictMudra(File imageFile) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/predict'),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'file',
          imageFile.path,
        ),
      );

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return PredictionResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to predict mudra: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error predicting mudra: $e');
    }
  }

  static Future<PredictionResponse> predictMudraWithUrl(String imageUrl) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/predict?file=$imageUrl'),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return PredictionResponse.fromJson(jsonData);
      } else {
        throw Exception('Failed to predict mudra: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error predicting mudra: $e');
    }
  }
}
