import 'env_config.dart';

class ApiConfig {
  static String get baseUrl => '${EnvConfig.nodeBackendUrl}/api';

  static const String signupEndpoint = '/auth/signup';
  static const String loginEndpoint = '/auth/login';
  static const String updateProgressEndpoint = '/progress/update';
  static const String getProgressEndpoint = '/progress';

  static String get signupUrl => '$baseUrl$signupEndpoint';
  static String get loginUrl => '$baseUrl$loginEndpoint';
  static String get updateProgressUrl => '$baseUrl$updateProgressEndpoint';
  static String getProgressUrl(String userId) => '$baseUrl$getProgressEndpoint/$userId';

  static const Duration timeout = Duration(seconds: 30);

  static Map<String, String> getHeaders({String? token}) {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }
}
