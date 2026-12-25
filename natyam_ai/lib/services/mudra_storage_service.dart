import 'package:shared_preferences/shared_preferences.dart';

class MudraStorageService {
  static const String _completedMudrasKey = 'completed_mudras';
  static const String _mudraScoresKey = 'mudra_scores';

  // Save a completed mudra
  static Future<void> markMudraComplete(String mudraName, int confidence) async {
    final prefs = await SharedPreferences.getInstance();

    // Get current completed mudras
    final completedMudras = await getCompletedMudras();

    // Add the mudra if not already completed
    if (!completedMudras.contains(mudraName)) {
      completedMudras.add(mudraName);
      await prefs.setStringList(_completedMudrasKey, completedMudras);
    }

    // Save the confidence score (highest score if multiple attempts)
    final currentScore = await getMudraScore(mudraName);
    if (confidence > currentScore) {
      await _saveMudraScore(mudraName, confidence);
    }
  }

  // Get list of completed mudras
  static Future<List<String>> getCompletedMudras() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_completedMudrasKey) ?? [];
  }

  // Check if a specific mudra is completed
  static Future<bool> isMudraCompleted(String mudraName) async {
    final completedMudras = await getCompletedMudras();
    return completedMudras.contains(mudraName);
  }

  // Get the confidence score for a mudra
  static Future<int> getMudraScore(String mudraName) async {
    final prefs = await SharedPreferences.getInstance();
    final scoresJson = prefs.getString(_mudraScoresKey);

    if (scoresJson == null) return 0;

    final scores = Map<String, dynamic>.from(
      Uri.splitQueryString(scoresJson),
    );

    return int.tryParse(scores[mudraName] ?? '0') ?? 0;
  }

  // Save mudra score
  static Future<void> _saveMudraScore(String mudraName, int confidence) async {
    final prefs = await SharedPreferences.getInstance();
    final scoresJson = prefs.getString(_mudraScoresKey) ?? '';

    Map<String, String> scores = {};
    if (scoresJson.isNotEmpty) {
      scores = Map<String, String>.from(
        Uri.splitQueryString(scoresJson),
      );
    }

    scores[mudraName] = confidence.toString();

    // Convert map to query string format
    final queryString = scores.entries
        .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
        .join('&');

    await prefs.setString(_mudraScoresKey, queryString);
  }

  // Get total completed mudras count
  static Future<int> getCompletedCount() async {
    final completedMudras = await getCompletedMudras();
    return completedMudras.length;
  }

  // Get completion percentage (out of total mudras)
  static Future<double> getCompletionPercentage(int totalMudras) async {
    final completedCount = await getCompletedCount();
    if (totalMudras == 0) return 0.0;
    return (completedCount / totalMudras) * 100;
  }

  // Clear all completion data (for testing or reset)
  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_completedMudrasKey);
    await prefs.remove(_mudraScoresKey);
  }

  // Get all mudra scores as a map
  static Future<Map<String, int>> getAllScores() async {
    final prefs = await SharedPreferences.getInstance();
    final scoresJson = prefs.getString(_mudraScoresKey) ?? '';

    if (scoresJson.isEmpty) return {};

    final scoresString = Map<String, String>.from(
      Uri.splitQueryString(scoresJson),
    );

    return scoresString.map(
      (key, value) => MapEntry(key, int.tryParse(value) ?? 0),
    );
  }
}
