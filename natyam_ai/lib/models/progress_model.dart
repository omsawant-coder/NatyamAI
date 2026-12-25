class MudraProgress {
  final bool completed;
  final String completedAt;

  MudraProgress({
    required this.completed,
    required this.completedAt,
  });

  factory MudraProgress.fromMap(Map<String, dynamic> map) {
    return MudraProgress(
      completed: map['completed'] ?? false,
      completedAt: map['completedAt'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'completed': completed,
      'completedAt': completedAt,
    };
  }
}

class UserProgress {
  final String userId;
  final int totalPoints;
  final int completedCount;
  final Map<String, MudraProgress> completedMudras;
  final String? lastUpdated;

  UserProgress({
    required this.userId,
    required this.totalPoints,
    required this.completedCount,
    required this.completedMudras,
    this.lastUpdated,
  });

  factory UserProgress.fromMap(Map<String, dynamic> map) {
    Map<String, MudraProgress> mudras = {};
    if (map['completedMudras'] != null) {
      (map['completedMudras'] as Map<String, dynamic>).forEach((key, value) {
        mudras[key] = MudraProgress.fromMap(value);
      });
    }

    return UserProgress(
      userId: map['userId'] ?? '',
      totalPoints: map['totalPoints'] ?? 0,
      completedCount: map['completedCount'] ?? 0,
      completedMudras: mudras,
      lastUpdated: map['lastUpdated'],
    );
  }

  Map<String, dynamic> toMap() {
    Map<String, dynamic> mudrasMap = {};
    completedMudras.forEach((key, value) {
      mudrasMap[key] = value.toMap();
    });

    return {
      'userId': userId,
      'totalPoints': totalPoints,
      'completedCount': completedCount,
      'completedMudras': mudrasMap,
      'lastUpdated': lastUpdated,
    };
  }

  bool isMudraCompleted(String mudraName) {
    return completedMudras.containsKey(mudraName) && 
           completedMudras[mudraName]!.completed;
  }
}
