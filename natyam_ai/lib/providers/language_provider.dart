import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/language_service.dart';

class LanguageProvider with ChangeNotifier {
  String _currentLanguageCode = 'en';
  LanguageData? _languageData;
  bool _isLoading = true;

  String get currentLanguageCode => _currentLanguageCode;
  LanguageData? get languageData => _languageData;
  bool get isLoading => _isLoading;

  LanguageProvider() {
    _loadSavedLanguage();
  }

  Future<void> _loadSavedLanguage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentLanguageCode = prefs.getString('language_code') ?? 'en';
      await _loadLanguageData();
    } catch (e) {
      _currentLanguageCode = 'en';
      await _loadLanguageData();
    }
  }

  Future<void> _loadLanguageData() async {
    try {
      _isLoading = true;
      notifyListeners();

      _languageData = await LanguageService.loadLanguage(_currentLanguageCode);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changeLanguage(String languageCode) async {
    if (_currentLanguageCode == languageCode) return;

    _currentLanguageCode = languageCode;
    await _loadLanguageData();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', languageCode);
  }

  String getLanguageName(String code) {
    switch (code) {
      case 'en':
        return 'English';
      case 'hi':
        return 'हिंदी (Hindi)';
      case 'mr':
        return 'मराठी (Marathi)';
      case 'te':
        return 'తెలుగు (Telugu)';
      case 'ta':
        return 'தமிழ் (Tamil)';
      case 'sa':
        return 'संस्कृतम् (Sanskrit)';
      default:
        return 'English';
    }
  }
}
