import 'package:flutter/foundation.dart';
import '../services/analytics_service.dart';
import '../models/difficulty.dart';

/// Provider for analytics and progress tracking.
class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _service = AnalyticsService();
  
  // Analytics state
  Map<String, dynamic> _analyticsReport = {};
  List<Map<String, dynamic>> _sessionHistory = [];
  List<Map<String, dynamic>> _weeklyProgress = [];
  List<Map<String, dynamic>> _monthlyProgress = [];
  List<String> _performanceInsights = [];
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  
  Map<String, dynamic> get analyticsReport => Map.from(_analyticsReport);
  List<Map<String, dynamic>> get sessionHistory => List.from(_sessionHistory);
  List<Map<String, dynamic>> get weeklyProgress => List.from(_weeklyProgress);
  List<Map<String, dynamic>> get monthlyProgress => List.from(_monthlyProgress);
  List<String> get performanceInsights => List.from(_performanceInsights);
  
  /// Load analytics data from storage.
  Future<void> loadAnalytics() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      await _service.loadAnalytics();
      _updateFromService();
    } catch (e) {
      debugPrint('Error loading analytics: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  /// Record a quiz session.
  Future<void> recordQuizSession({
    required int questionsAnswered,
    required int correctAnswers,
    required int timeSpentSeconds,
    required List<String> categories,
    required Map<Difficulty, int> difficultyBreakdown,
    required double scorePercentage,
  }) async {
    try {
      await _service.recordSession(
        questionsAnswered: questionsAnswered,
        correctAnswers: correctAnswers,
        timeSpentSeconds: timeSpentSeconds,
        categories: categories,
        difficultyBreakdown: difficultyBreakdown,
        scorePercentage: scorePercentage,
        sessionDate: DateTime.now(),
      );
      
      _updateFromService();
      notifyListeners();
    } catch (e) {
      debugPrint('Error recording quiz session: $e');
    }
  }
  
  /// Record a session from quiz results.
  Future<void> recordSessionFromQuiz({
    required int totalQuestions,
    required int correctAnswers,
    required int timeSpentSeconds,
    required List<String> categories,
    required Map<Difficulty, int> difficultyBreakdown,
  }) async {
    final scorePercentage = totalQuestions > 0 ? correctAnswers / totalQuestions : 0.0;
    
    await recordQuizSession(
      questionsAnswered: totalQuestions,
      correctAnswers: correctAnswers,
      timeSpentSeconds: timeSpentSeconds,
      categories: categories,
      difficultyBreakdown: difficultyBreakdown,
      scorePercentage: scorePercentage,
    );
  }
  
  /// Get performance by category.
  Map<String, Map<String, dynamic>> getCategoryPerformance() {
    return _service.getCategoryPerformance();
  }
  
  /// Get performance by difficulty.
  Map<String, Map<String, dynamic>> getDifficultyPerformance() {
    return _service.getDifficultyPerformance();
  }
  
  /// Get streak information.
  Map<String, dynamic> getStreakInfo() {
    return _service.getStreakInfo();
  }
  
  /// Get comprehensive statistics.
  Map<String, dynamic> getStatistics() {
    final totalSessions = _analyticsReport['totalSessions'] as int? ?? 0;
    final totalQuestions = _analyticsReport['totalQuestionsAnswered'] as int? ?? 0;
    final totalCorrect = _analyticsReport['totalCorrectAnswers'] as int? ?? 0;
    final totalTime = _analyticsReport['totalTimeSpent'] as int? ?? 0;
    final avgAccuracy = _analyticsReport['averageAccuracy'] as double? ?? 0.0;
    final bestScore = _analyticsReport['bestScore'] as double? ?? 0.0;
    final streak = _analyticsReport['streakDays'] as int? ?? 0;
    
    return {
      'totalSessions': totalSessions,
      'totalQuestions': totalQuestions,
      'totalCorrect': totalCorrect,
      'totalTimeSpent': totalTime,
      'averageAccuracy': avgAccuracy,
      'bestScore': bestScore,
      'currentStreak': streak,
      'averageTimePerQuestion': totalQuestions > 0 ? totalTime / totalQuestions : 0,
      'completionRate': totalSessions > 0 ? 1.0 : 0.0, // Assuming all sessions are completed
    };
  }
  
  /// Get progress over time for charts.
  Map<String, List<Map<String, dynamic>>> getProgressData() {
    return {
      'weekly': _weeklyProgress,
      'monthly': _monthlyProgress,
    };
  }
  
  /// Get performance trends.
  Map<String, dynamic> getPerformanceTrends() {
    if (_weeklyProgress.length < 2) {
      return {
        'trend': 'stable',
        'improvement': 0.0,
        'message': 'Not enough data to determine trend',
      };
    }
    
    final recentWeeks = _weeklyProgress.take(4).toList();
    if (recentWeeks.length < 2) {
      return {
        'trend': 'stable',
        'improvement': 0.0,
        'message': 'Not enough recent data',
      };
    }
    
    final firstScore = recentWeeks.last['averageScore'] as double? ?? 0.0;
    final lastScore = recentWeeks.first['averageScore'] as double? ?? 0.0;
    final improvement = lastScore - firstScore;
    
    String trend;
    String message;
    
    if (improvement > 0.1) {
      trend = 'improving_rapidly';
      message = 'Your performance is improving rapidly!';
    } else if (improvement > 0.05) {
      trend = 'improving';
      message = 'You\'re making steady progress.';
    } else if (improvement > -0.05) {
      trend = 'stable';
      message = 'Your performance is stable.';
    } else if (improvement > -0.1) {
      trend = 'declining';
      message = 'Consider reviewing previous topics.';
    } else {
      trend = 'declining_rapidly';
      message = 'Focus on fundamentals and practice more.';
    }
    
    return {
      'trend': trend,
      'improvement': improvement,
      'improvementPercentage': (improvement * 100).toStringAsFixed(1),
      'message': message,
      'firstScore': firstScore,
      'lastScore': lastScore,
    };
  }
  
  /// Get recommendations based on analytics.
  List<String> getRecommendations() {
    final recommendations = <String>[];
    final stats = getStatistics();
    final trends = getPerformanceTrends();
    final categoryPerf = getCategoryPerformance();
    
    final totalSessions = stats['totalSessions'] as int;
    final avgAccuracy = stats['averageAccuracy'] as double;
    final streak = stats['currentStreak'] as int;
    
    if (totalSessions == 0) {
      recommendations.add('Complete your first quiz to unlock personalized recommendations.');
      return recommendations;
    }
    
    // Session frequency
    if (totalSessions < 5) {
      recommendations.add('Take more quizzes to establish a baseline for personalized recommendations.');
    } else if (totalSessions < 10) {
      recommendations.add('Great start! Try to maintain a consistent practice schedule.');
    }
    
    // Accuracy-based recommendations
    if (avgAccuracy < 0.4) {
      recommendations.add('Focus on understanding basic concepts before attempting harder questions.');
      recommendations.add('Try the "Easy" difficulty level to build confidence.');
    } else if (avgAccuracy < 0.6) {
      recommendations.add('Practice more to improve accuracy. Review incorrect answers carefully.');
      recommendations.add('Consider using the voice feature for a different learning approach.');
    } else if (avgAccuracy < 0.8) {
      recommendations.add('Good progress! Challenge yourself with "Medium" difficulty questions.');
      recommendations.add('Try to maintain your current accuracy while increasing speed.');
    } else {
      recommendations.add('Excellent accuracy! Try "Hard" difficulty for a greater challenge.');
      recommendations.add('Consider helping others learn - teaching reinforces your knowledge.');
    }
    
    // Streak-based recommendations
    if (streak >= 7) {
      recommendations.add('Amazing $streak-day streak! Keep up the daily practice.');
    } else if (streak >= 3) {
      recommendations.add('Great $streak-day streak! Consistency leads to mastery.');
    } else {
      recommendations.add('Try to practice daily to build a learning habit.');
    }
    
    // Trend-based recommendations
    if (trends['trend'] == 'declining' || trends['trend'] == 'declining_rapidly') {
      recommendations.add('Your performance trend is declining. Take a break and review fundamentals.');
      recommendations.add('Consider revisiting earlier topics to reinforce understanding.');
    }
    
    // Category-specific recommendations
    if (categoryPerf.isNotEmpty) {
      final weakestEntry = categoryPerf.entries.reduce((a, b) => 
        (a.value['accuracy'] as double) < (b.value['accuracy'] as double) ? a : b
      );
      
      if ((weakestEntry.value['accuracy'] as double) < 0.5) {
        recommendations.add('Focus on improving your ${weakestEntry.key} skills - it\'s your weakest area.');
      }
    }
    
    return recommendations;
  }
  
  /// Reset all analytics data.
  Future<void> resetAnalytics() async {
    await _service.resetAnalytics();
    _updateFromService();
    notifyListeners();
  }
  
  /// Update local state from service.
  void _updateFromService() {
    _analyticsReport = _service.getAnalyticsReport();
    _sessionHistory = _service.getSessionHistory();
    _weeklyProgress = _service.getWeeklyProgress();
    _monthlyProgress = _service.getMonthlyProgress();
    _performanceInsights = _service.getPerformanceInsights();
  }
}