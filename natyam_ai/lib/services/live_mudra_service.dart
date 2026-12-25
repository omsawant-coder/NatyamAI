import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/live_mudra_response.dart';
import '../config/env_config.dart';

class LiveMudraService {
  static String get baseUrl => EnvConfig.nodeBackendUrl;

  static Future<LiveMudraResponse> getLiveMudra() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/live-mudra'),
      ).timeout(
        const Duration(seconds: 2),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        return LiveMudraResponse.fromJson(jsonData);
      } else {
        return LiveMudraResponse(
          success: false,
          message: 'Failed to fetch live mudra data',
        );
      }
    } catch (e) {
      return LiveMudraResponse(
        success: false,
        message: 'Error: ${e.toString()}',
      );
    }
  }
}
