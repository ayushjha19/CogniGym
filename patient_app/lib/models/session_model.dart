class DailySessionModel {
  final String id;
  final String date;
  String status; // 'pending', 'in_progress', 'completed'
  final int totalGames;
  int completedGames;
  final List<String> gameTypes;
  final String recommendedDifficulty;

  DailySessionModel({
    required this.id,
    required this.date,
    this.status = 'pending',
    this.totalGames = 3,
    this.completedGames = 0,
    this.gameTypes = const ['memory_match', 'remember_recall', 'routine_recall'],
    this.recommendedDifficulty = 'easy',
  });

  factory DailySessionModel.fromJson(Map<String, dynamic> json) {
    return DailySessionModel(
      id: json['id'] as String,
      date: json['date'] as String? ?? DateTime.now().toIso8601String().substring(0, 10),
      status: json['status'] as String? ?? 'pending',
      totalGames: json['total_games'] as int? ?? 3,
      completedGames: json['completed_games'] as int? ?? 0,
      gameTypes: (json['game_types'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? 
          ['memory_match', 'remember_recall', 'routine_recall'],
      recommendedDifficulty: json['recommended_difficulty'] as String? ?? 'easy',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date,
      'status': status,
      'total_games': totalGames,
      'completed_games': completedGames,
      'game_types': gameTypes,
      'recommended_difficulty': recommendedDifficulty,
    };
  }
}
