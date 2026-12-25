import 'dart:convert';
import 'package:flutter/services.dart';

class VideoService {
  static Map<String, List<String>>? _cachedVideos;

  /// Load video links from JSON file
  static Future<Map<String, List<String>>> loadVideos() async {
    if (_cachedVideos != null) {
      return _cachedVideos!;
    }

    try {
      final String response =
          await rootBundle.loadString('assets/data/mudra_videos.json');
      final Map<String, dynamic> data = json.decode(response);

      _cachedVideos = data.map((key, value) {
        return MapEntry(key, List<String>.from(value));
      });

      return _cachedVideos!;
    } catch (e) {
      print('Error loading videos: $e');
      return {};
    }
  }

  /// Get videos for a specific mudra
  static Future<List<String>> getVideosForMudra(String mudraName) async {
    final videos = await loadVideos();
    return videos[mudraName] ?? [];
  }

  /// Extract YouTube video ID from URL
  static String? extractVideoId(String url) {
    // Handle different YouTube URL formats
    final patterns = [
      RegExp(r'youtube\.com/watch\?v=([a-zA-Z0-9_-]+)'),
      RegExp(r'youtu\.be/([a-zA-Z0-9_-]+)'),
      RegExp(r'youtube\.com/shorts/([a-zA-Z0-9_-]+)'),
    ];

    for (var pattern in patterns) {
      final match = pattern.firstMatch(url);
      if (match != null) {
        return match.group(1);
      }
    }

    return null;
  }

  /// Get YouTube thumbnail URL for a video ID
  static String getThumbnailUrl(String videoId) {
    return 'https://img.youtube.com/vi/$videoId/mqdefault.jpg';
  }

  /// Get high quality YouTube thumbnail URL
  static String getHQThumbnailUrl(String videoId) {
    return 'https://img.youtube.com/vi/$videoId/maxresdefault.jpg';
  }
}
