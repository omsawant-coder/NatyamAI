class LiveMudraResponse {
  final bool success;
  final String message;
  final LiveMudraData? data;

  LiveMudraResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory LiveMudraResponse.fromJson(Map<String, dynamic> json) {
    return LiveMudraResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? LiveMudraData.fromJson(json['data'])
          : null,
    );
  }
}

class LiveMudraData {
  final String? detectedMudraName;
  final double confidence;
  final String? lastUpdatedAt;

  LiveMudraData({
    this.detectedMudraName,
    required this.confidence,
    this.lastUpdatedAt,
  });

  factory LiveMudraData.fromJson(Map<String, dynamic> json) {
    return LiveMudraData(
      detectedMudraName: json['detectedMudraName'],
      confidence: (json['confidence'] ?? 0).toDouble(),
      lastUpdatedAt: json['lastUpdatedAt'],
    );
  }
}
