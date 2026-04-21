import 'package:flutter/foundation.dart';
import '../models/social_comparison.dart';
import '../services/social_comparison_service.dart';

/// Provider for social comparison state management.
class SocialComparisonProvider extends ChangeNotifier {
  List<SocialComparison> _comparisons = [];
  bool _isLoading = false;
  String? _selectedDifficulty;
  String? _userNickname;
  int? _userRank;

  List<SocialComparison> get comparisons => _comparisons;
  bool get isLoading => _isLoading;
  String? get selectedDifficulty => _selectedDifficulty;
  String? get userNickname => _userNickname;
  int? get userRank => _userRank;

  /// Loads comparison data.
  Future<void> loadComparisons({String? difficulty}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _selectedDifficulty = difficulty;
      _comparisons = await SocialComparisonService.getComparisonData(
        difficulty: difficulty,
      );
      
      // Load user nickname
      _userNickname = await SocialComparisonService.getUserNickname();
    } catch (e) {
      // Handle error silently for now
      _comparisons = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Submits a score for anonymous sharing.
  Future<void> submitScore({
    required double score,
    required int iqScore,
    required String difficulty,
    required int totalQuestions,
    required int correctAnswers,
    required double timePerQuestion,
  }) async {
    await SocialComparisonService.submitScore(
      score: score,
      iqScore: iqScore,
      difficulty: difficulty,
      totalQuestions: totalQuestions,
      correctAnswers: correctAnswers,
      timePerQuestion: timePerQuestion,
    );
    
    // Reload comparisons to include the new score
    await loadComparisons(difficulty: difficulty);
    
    // Calculate user rank
    _userRank = await SocialComparisonService.getUserRank(
      score: score,
      difficulty: difficulty,
    );
    
    notifyListeners();
  }

  /// Sets the user's nickname.
  Future<void> setNickname(String nickname) async {
    await SocialComparisonService.setUserNickname(nickname);
    _userNickname = nickname;
    notifyListeners();
  }

  /// Gets statistics for the current filter.
  Future<ComparisonStats> getStatistics() async {
    return await SocialComparisonService.getStatistics(
      difficulty: _selectedDifficulty,
    );
  }

  /// Clears all comparison data.
  Future<void> clearAllData() async {
    await SocialComparisonService.clearAllData();
    _comparisons = [];
    _userRank = null;
    notifyListeners();
  }

  /// Gets the user's position in the leaderboard for a given score.
  Future<int?> calculateUserRank({
    required double score,
    required String difficulty,
  }) async {
    _userRank = await SocialComparisonService.getUserRank(
      score: score,
      difficulty: difficulty,
    );
    notifyListeners();
    return _userRank;
  }

  /// Gets performance insights based on comparison data.
  Map<String, dynamic> getPerformanceInsights() {
    if (_comparisons.isEmpty) {
      return {
        'message': 'Not enough data for comparison',
        'suggestion': 'Complete more quizzes to see how you compare',
      };
    }

    final userScore = _comparisons.isNotEmpty ? _comparisons.first.score : 0.0;
    final averageScore = _comparisons
        .map((c) => c.score)
        .reduce((a, b) => a + b) / _comparisons.length;
    
    final difference = userScore - averageScore;
    final percentageDifference = (difference / averageScore * 100).abs();

    if (difference > 0.1) {
      return {
        'message': 'You\'re performing better than average!',
        'suggestion': 'Try a higher difficulty level',
        'difference': '${percentageDifference.toStringAsFixed(1)}% above average',
        'icon': 'trending_up',
      };
    } else if (difference < -0.1) {
      return {
        'message': 'You have room for improvement',
        'suggestion': 'Practice more questions in this difficulty',
        'difference': '${percentageDifference.toStringAsFixed(1)}% below average',
        'icon': 'trending_down',
      };
    } else {
      return {
        'message': 'You\'re performing at average level',
        'suggestion': 'Keep practicing to improve',
        'difference': 'Close to average',
        'icon': 'trending_flat',
      };
    }
  }
}