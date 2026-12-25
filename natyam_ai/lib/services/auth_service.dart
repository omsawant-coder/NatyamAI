import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../config/api_config.dart';
import 'api_service.dart';

class AuthService {
  final ApiService _apiService = ApiService();
  static const String _userKey = 'user_data';

  Future<void> _saveUserData(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, user.toMap().toString());
  }

  Future<void> _clearStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }

  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String name,
    required String mobile,
  }) async {
    try {
      final response = await _apiService.post(
        url: ApiConfig.signupUrl,
        body: {
          'email': email,
          'password': password,
          'name': name,
          'mobile': mobile,
        },
      );

      if (response['success'] == true && response['data'] != null) {
        final user = UserModel.fromMap(response['data']);
        await _saveUserData(user);
        return user;
      }
      return null;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _apiService.post(
        url: ApiConfig.loginUrl,
        body: {
          'email': email,
          'password': password,
        },
      );

      if (response['success'] == true && response['data'] != null) {
        final user = UserModel.fromMap(response['data']);
        await _saveUserData(user);
        return user;
      }
      return null;
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> signOut() async {
    await _clearStorage();
  }

  Future<UserModel?> getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString(_userKey);
      if (userData != null && userData.isNotEmpty) {
        return null;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> isAuthenticated() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_userKey);
  }

  String _handleError(dynamic error) {
    if (error is String) {
      return error;
    }
    return 'An unexpected error occurred';
  }
}
