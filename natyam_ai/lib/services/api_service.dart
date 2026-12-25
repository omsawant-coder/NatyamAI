import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';

class ApiService {
  Future<Map<String, dynamic>> post({
    required String url,
    required Map<String, dynamic> body,
    String? token,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: ApiConfig.getHeaders(token: token),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> get({
    required String url,
    String? token,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: ApiConfig.getHeaders(token: token),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> put({
    required String url,
    required Map<String, dynamic> body,
    String? token,
  }) async {
    try {
      final response = await http
          .put(
            Uri.parse(url),
            headers: ApiConfig.getHeaders(token: token),
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(response.body);
    } else {
      final error = jsonDecode(response.body);
      throw error['message'] ?? 'Request failed with status ${response.statusCode}';
    }
  }

  String _handleError(dynamic error) {
    if (error is String) {
      return error;
    }
    return 'Network error: Please check your connection';
  }
}
