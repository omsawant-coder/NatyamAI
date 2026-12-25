class MudraImprovement {
  final String mudra;
  final List<String> range60To80;
  final List<String> range40To60;
  final List<String> below40;

  MudraImprovement({
    required this.mudra,
    required this.range60To80,
    required this.range40To60,
    required this.below40,
  });

  factory MudraImprovement.fromJson(Map<String, dynamic> json) {
    return MudraImprovement(
      mudra: json['mudra'] ?? '',
      range60To80: List<String>.from(json['60_80'] ?? []),
      range40To60: List<String>.from(json['40_60'] ?? []),
      below40: List<String>.from(json['below_40'] ?? []),
    );
  }

  List<String> getImprovementsForConfidence(int confidence) {
    if (confidence >= 80) {
      return [];
    } else if (confidence >= 60) {
      return range60To80;
    } else if (confidence >= 40) {
      return range40To60;
    } else {
      return below40;
    }
  }

  String getConfidenceRangeLabel(int confidence) {
    if (confidence >= 80) {
      return 'Excellent! (80%+)';
    } else if (confidence >= 60) {
      return 'Good (60-80%)';
    } else if (confidence >= 40) {
      return 'Needs Practice (40-60%)';
    } else {
      return 'Keep Practicing (Below 40%)';
    }
  }
}
