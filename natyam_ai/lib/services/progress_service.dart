import '../config/api_config.dart';
import '../models/progress_model.dart';
import 'api_service.dart';

class ProgressService {
  final ApiService _apiService = ApiService();

  Future<UserProgress?> updateProgress({
    required String userId,
    required String mudraName,
    required bool isCompleted,
  }) async {
    try {
      final response = await _apiService.post(
        url: ApiConfig.updateProgressUrl,
        body: {
          'userId': userId,
          'mudraName': mudraName,
          'isCompleted': isCompleted,
        },
      );

      if (response['success'] == true && response['data'] != null) {
        return UserProgress.fromMap({
          'userId': userId,
          ...response['data'],
        });
      }
      return null;
    } catch (e) {
      throw 'Failed to update progress: $e';
    }
  }

  Future<UserProgress?> getProgress(String userId) async {
    try {
      final response = await _apiService.get(
        url: ApiConfig.getProgressUrl(userId),
      );

      if (response['success'] == true && response['data'] != null) {
        return UserProgress.fromMap(response['data']);
      }
      return null;
    } catch (e) {
      throw 'Failed to fetch progress: $e';
    }
  }
}
