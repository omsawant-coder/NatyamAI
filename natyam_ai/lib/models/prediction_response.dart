class PredictionResponse {
  final bool success;
  final String message;
  final String prediction;
  final int confidence;
  final int handsDetected;

  PredictionResponse({
    required this.success,
    required this.message,
    required this.prediction,
    required this.confidence,
    required this.handsDetected,
  });

  factory PredictionResponse.fromJson(Map<String, dynamic> json) {
    return PredictionResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      prediction: json['prediction'] ?? '',
      confidence: (json['confidence'] as num).toInt(),
      handsDetected: json['hands_detected'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'prediction': prediction,
      'confidence': confidence,
      'hands_detected': handsDetected,
    };
  }
}
