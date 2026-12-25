import 'package:flutter/material.dart';
import '../models/progress_model.dart';
import '../services/progress_service.dart';

class ProgressProvider with ChangeNotifier {
  final ProgressService _progressService = ProgressService();
  UserProgress? _userProgress;
  bool _isLoading = false;
  String? _errorMessage;

  UserProgress? get userProgress => _userProgress;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalPoints => _userProgress?.totalPoints ?? 0;
  int get completedCount => _userProgress?.completedCount ?? 0;

  bool isMudraCompleted(String mudraName) {
    return _userProgress?.isMudraCompleted(mudraName) ?? false;
  }

  Future<void> loadProgress(String userId) async {
    try {
      _isLoading = true;
      notifyListeners();

      _userProgress = await _progressService.getProgress(userId);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> markMudraComplete({
    required String userId,
    required String mudraName,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final updatedProgress = await _progressService.updateProgress(
        userId: userId,
        mudraName: mudraName,
        isCompleted: true,
      );

      if (updatedProgress != null) {
        _userProgress = updatedProgress;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
