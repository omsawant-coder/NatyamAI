import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/mudra_improvement.dart';

class ImprovementsService {
  static List<MudraImprovement>? _cachedImprovements;

  static Future<List<MudraImprovement>> loadImprovements() async {
    if (_cachedImprovements != null) {
      return _cachedImprovements!;
    }

    try {
      final String jsonString = await rootBundle.loadString(
        'assets/data/mudra_improvements.json',
      );
      final List<dynamic> jsonData = json.decode(jsonString);

      _cachedImprovements = jsonData
          .map((json) => MudraImprovement.fromJson(json))
          .toList();

      return _cachedImprovements!;
    } catch (e) {
      throw Exception('Error loading improvements data: $e');
    }
  }

  static Future<MudraImprovement?> getImprovementForMudra(
    String mudraName,
  ) async {
    final improvements = await loadImprovements();
    try {
      return improvements.firstWhere(
        (improvement) =>
            improvement.mudra.toLowerCase() == mudraName.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }
}
