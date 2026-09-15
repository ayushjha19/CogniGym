class GameResultModel {
  final String id;
  final String sessionId;
  final String gameType; // 'memory_match', 'remember_recall', 'routine_recall'
  final String difficultyLevel; // 'easy', 'medium', 'hard'
  final double score;
  final double accuracy;
  final double reactionTimeSeconds;
  final int errorsCount;
  final int hintsUsed;
  final DateTime startedAt;
  final DateTime completedAt;
  String syncStatus; // 'pending', 'syncing', 'synced'
  DateTime? syncedAt;

  GameResultModel({
    required this.id,
    required this.sessionId,
    required this.gameType,
    required this.difficultyLevel,
    required this.score,
    required this.accuracy,
    required this.reactionTimeSeconds,
    this.errorsCount = 0,
    this.hintsUsed = 0,
    required this.startedAt,
    required this.completedAt,
    this.syncStatus = 'pending',
    this.syncedAt,
  });

  factory GameResultModel.fromJson(Map<String, dynamic> json) {
    return GameResultModel(
      id: json['id'] as String,
      sessionId: json['session_id'] as String? ?? '',
      gameType: json['game_type'] as String,
      difficultyLevel: json['difficulty_level'] as String? ?? 'easy',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0.0,
      reactionTimeSeconds: (json['reaction_time_seconds'] as num?)?.toDouble() ?? 0.0,
      errorsCount: json['errors_count'] as int? ?? 0,
      hintsUsed: json['hints_used'] as int? ?? 0,
      startedAt: DateTime.tryParse(json['started_at'] as String? ?? '') ?? DateTime.now(),
      completedAt: DateTime.tryParse(json['completed_at'] as String? ?? '') ?? DateTime.now(),
      syncStatus: json['sync_status'] as String? ?? 'pending',
      syncedAt: json['synced_at'] != null ? DateTime.tryParse(json['synced_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_id': sessionId,
      'game_type': gameType,
      'difficulty_level': difficultyLevel,
      'score': score,
      'accuracy': accuracy,
      'reaction_time_seconds': reactionTimeSeconds,
      'errors_count': errorsCount,
      'hints_used': hintsUsed,
      'started_at': startedAt.toIso8601String(),
      'completed_at': completedAt.toIso8601String(),
      'sync_status': syncStatus,
      'synced_at': syncedAt?.toIso8601String(),
    };
  }
}
