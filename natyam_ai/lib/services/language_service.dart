import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/mudra.dart';

class LanguageData {
  final String appTitle;
  final String searchHint;
  final String noMudrasFound;
  final String meaning;
  final String description;
  final String practiceButton;
  final String practiceStarted;
  final String language;
  final String selectLanguage;
  final List<Mudra> mudras;

  LanguageData({
    required this.appTitle,
    required this.searchHint,
    required this.noMudrasFound,
    required this.meaning,
    required this.description,
    required this.practiceButton,
    required this.practiceStarted,
    required this.language,
    required this.selectLanguage,
    required this.mudras,
  });

  factory LanguageData.fromJson(Map<String, dynamic> json) {
    final mudrasJson = json['mudras'] as List;

    return LanguageData(
      appTitle: json['app_title'] as String,
      searchHint: json['search_hint'] as String,
      noMudrasFound: json['no_mudras_found'] as String,
      meaning: json['meaning'] as String,
      description: json['description'] as String,
      practiceButton: json['practice_button'] as String,
      practiceStarted: json['practice_started'] as String,
      language: json['language'] as String,
      selectLanguage: json['select_language'] as String,
      mudras: List.generate(mudrasJson.length, (index) {
        final mudraJson = mudrasJson[index];
        return Mudra(
          name: mudraJson['name'] as String,
          meaning: mudraJson['meaning'] as String,
          description: mudraJson['description'] as String,
          imagePath: LanguageService._getImagePathByIndex(index),
        );
      }),
    );
  }

  String formatPracticeButton(String mudraName) {
    return practiceButton.replaceAll('{mudra}', mudraName);
  }

  String formatPracticeStarted(String mudraName) {
    return practiceStarted.replaceAll('{mudra}', mudraName);
  }
}

class LanguageService {
  static String _getImagePathByIndex(int index) {
    // Map mudra index to image filename
    // This assumes mudras are in the same order in all language JSON files
    final imageFiles = [
      'Pathaka.jpg',          // 0
      'Tripathaka.jpg',       // 1
      'Ardhapataka.jpg',      // 2
      'Mayura.jpg',           // 3
      'Katrimukha.jpg',       // 4
      'Ardhachandran.jpg',    // 5
      'Aralam.jpg',           // 6
      'Shukatundam.jpg',      // 7
      'Mushti.jpg',           // 8
      'Sikharam.jpg',         // 9
      'Kapith.jpg',           // 10
      'Katakamukha_1.jpg',    // 11
      'Suchi.jpg',            // 12
      'Chandrakala.jpg',      // 13
      'Padmakosha.jpg',       // 14
      'Sarpasirsha.jpg',      // 15
      'Mrigasirsha.jpg',      // 16
      'Simhamukham.jpg',      // 17
      'Kangulam.jpg',         // 18
      'Alapadmam.jpg',        // 19
      'Mukulam.jpg',          // 20
      'Chaturam.jpg',         // 21
      'Bramaram.jpg',         // 22
      'Hamsasyam.jpg',        // 23
      'Hamsapaksha.jpg',      // 24
      'Tamarachudam.jpg',     // 25
      'Trishulam.jpg',        // 26
    ];

    if (index >= 0 && index < imageFiles.length) {
      return 'assets/${imageFiles[index]}';
    }
    return 'assets/Pathaka.jpg'; // Default fallback
  }

  static Future<LanguageData> loadLanguage(String languageCode) async {
    final String jsonString =
        await rootBundle.loadString('assets/languages/$languageCode.json');
    final Map<String, dynamic> jsonData = json.decode(jsonString);
    return LanguageData.fromJson(jsonData);
  }
}
