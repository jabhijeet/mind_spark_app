import 'package:flutter/material.dart';

/// Model for social comparison data (anonymous score sharing).
class SocialComparison {
  final String userId; // Anonymous ID
  final String? nickname; // Optional nickname
  final double score; // Percentage score (0.0-1.0)
  final int iqScore; // IQ score
  final String difficulty; // Difficulty level
  final DateTime timestamp;
  final int totalQuestions;
  final int correctAnswers;
  final double timePerQuestion; // Average time per question in seconds

  SocialComparison({
    required this.userId,
    this.nickname,
    required this.score,
    required this.iqScore,
    required this.difficulty,
    required this.timestamp,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.timePerQuestion,
  });

  /// Creates a SocialComparison from a map (e.g., from JSON).
  factory SocialComparison.fromMap(Map<String, dynamic> map) {
    return SocialComparison(
      userId: map['userId'] as String,
      nickname: map['nickname'] as String?,
      score: (map['score'] as num).toDouble(),
      iqScore: map['iqScore'] as int,
      difficulty: map['difficulty'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      totalQuestions: map['totalQuestions'] as int,
      correctAnswers: map['correctAnswers'] as int,
      timePerQuestion: (map['timePerQuestion'] as num).toDouble(),
    );
  }

  /// Converts this SocialComparison to a map (e.g., for JSON serialization).
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'nickname': nickname,
      'score': score,
      'iqScore': iqScore,
      'difficulty': difficulty,
      'timestamp': timestamp.toIso8601String(),
      'totalQuestions': totalQuestions,
      'correctAnswers': correctAnswers,
      'timePerQuestion': timePerQuestion,
    };
  }

  /// Gets a display name for the user (nickname or anonymous ID).
  String get displayName {
    if (nickname != null && nickname!.isNotEmpty) {
      return nickname!;
    }
    return 'User ${userId.substring(0, 6)}...';
  }

  /// Gets the accuracy percentage.
  double get accuracy => correctAnswers / totalQuestions;

  /// Gets formatted score percentage.
  String get formattedScore => '${(score * 100).toStringAsFixed(1)}%';

  /// Gets formatted accuracy percentage.
  String get formattedAccuracy => '${(accuracy * 100).toStringAsFixed(1)}%';

  /// Gets formatted time per question.
  String get formattedTimePerQuestion => '${timePerQuestion.toStringAsFixed(1)}s';

  /// Gets a performance category based on score.
  String get performanceCategory {
    if (score >= 0.9) return 'Excellent';
    if (score >= 0.8) return 'Great';
    if (score >= 0.7) return 'Good';
    if (score >= 0.6) return 'Average';
    return 'Needs Practice';
  }

  /// Gets color for performance category.
  static Color getPerformanceColor(String category) {
    switch (category) {
      case 'Excellent':
        return Colors.green;
      case 'Great':
        return Colors.lightGreen;
      case 'Good':
        return Colors.blue;
      case 'Average':
        return Colors.orange;
      case 'Needs Practice':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

/// Model for aggregated comparison statistics.
class ComparisonStats {
  final double averageScore;
  final double medianScore;
  final double top10Percentile;
  final double bottom10Percentile;
  final int totalParticipants;
  final Map<String, int> difficultyDistribution;
  final Map<String, double> averageScoreByDifficulty;

  ComparisonStats({
    required this.averageScore,
    required this.medianScore,
    required this.top10Percentile,
    required this.bottom10Percentile,
    required this.totalParticipants,
    required this.difficultyDistribution,
    required this.averageScoreByDifficulty,
  });

  /// Creates a ComparisonStats from a map.
  factory ComparisonStats.fromMap(Map<String, dynamic> map) {
    return ComparisonStats(
      averageScore: (map['averageScore'] as num).toDouble(),
      medianScore: (map['medianScore'] as num).toDouble(),
      top10Percentile: (map['top10Percentile'] as num).toDouble(),
      bottom10Percentile: (map['bottom10Percentile'] as num).toDouble(),
      totalParticipants: map['totalParticipants'] as int,
      difficultyDistribution: Map<String, int>.from(map['difficultyDistribution'] as Map),
      averageScoreByDifficulty: Map<String, double>.from(map['averageScoreByDifficulty'] as Map),
    );
  }

  /// Gets formatted average score.
  String get formattedAverageScore => '${(averageScore * 100).toStringAsFixed(1)}%';

  /// Gets formatted median score.
  String get formattedMedianScore => '${(medianScore * 100).toStringAsFixed(1)}%';

  /// Gets formatted top 10% score.
  String get formattedTop10Percentile => '${(top10Percentile * 100).toStringAsFixed(1)}%';

  /// Gets formatted bottom 10% score.
  String get formattedBottom10Percentile => '${(bottom10Percentile * 100).toStringAsFixed(1)}%';
}