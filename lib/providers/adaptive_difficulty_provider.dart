import 'package:flutter/foundation.dart';
import '../services/adaptive_difficulty_service.dart';
import '../models/difficulty.dart';

/// Provider for adaptive difficulty state management.
/// Tracks user performance and adjusts question difficulty dynamically.
class AdaptiveDifficultyProvider extends ChangeNotifier {
  final AdaptiveDifficultyService _service = AdaptiveDifficultyService();
  
  // Performance tracking
  double _userRating = 1500.0;
  int _totalQuestionsAnswered = 0;
  int _correctAnswers = 0;
  double _accuracy = 0.0;
  double _averageResponseTime = 0.0;
  
  // Current recommended difficulty
  Difficulty _recommendedDifficulty = Difficulty.medium;
  
  // Performance insights
  String _performanceInsight = '';
  String _progressionMilestone = '';
  double _progressToNextLevel = 0.0;
  
  // Quiz performance tracking
  final Map<String, DateTime> _questionStartTimes = {};
  final Map<String, bool> _questionCorrectness = {};
  
  double get userRating => _userRating;
  int get totalQuestionsAnswered => _totalQuestionsAnswered;
  int get correctAnswers => _correctAnswers;
  double get accuracy => _accuracy;
  double get averageResponseTime => _averageResponseTime;
  Difficulty get recommendedDifficulty => _recommendedDifficulty;
  String get performanceInsight => _performanceInsight;
  String get progressionMilestone => _progressionMilestone;
  double get progressToNextLevel => _progressToNextLevel;
  
  /// Load performance data from storage and initialize service.
  Future<void> initialize() async {
    await _service.loadPerformance();
    _updateFromService();
    notifyListeners();
  }
  
  /// Start tracking a new quiz session.
  void startQuizSession() {
    _questionStartTimes.clear();
    _questionCorrectness.clear();
  }
  
  /// Start tracking time for a specific question.
  void startQuestionTracking(String questionId) {
    _questionStartTimes[questionId] = DateTime.now();
  }
  
  /// Record an answer for performance tracking.
  /// Call this after user answers a question.
  void recordAnswer({
    required String questionId,
    required bool isCorrect,
    required Difficulty questionDifficulty,
  }) {
    // Calculate response time
    final startTime = _questionStartTimes[questionId];
    double responseTime = 0.0;
    
    if (startTime != null) {
      responseTime = DateTime.now().difference(startTime).inMilliseconds / 1000.0;
    }
    
    // Record correctness
    _questionCorrectness[questionId] = isCorrect;
    
    // Update service with performance
    _service.updatePerformance(
      isCorrect: isCorrect,
      questionDifficulty: questionDifficulty,
      responseTimeSeconds: responseTime,
    );
    
    // Update local state from service
    _updateFromService();
    notifyListeners();
  }
  
  /// Complete a quiz session and calculate overall performance.
  /// Returns the recommended difficulty for next quiz.
  Future<Difficulty> completeQuizSession() async {
    // Calculate quiz score percentage
    final totalQuestions = _questionCorrectness.length;
    final correctCount = _questionCorrectness.values.where((correct) => correct).length;
    final quizScore = totalQuestions > 0 ? correctCount / totalQuestions : 0.0;
    
    // Calculate average response time (simplified - we don't track all response times)
    // For now, use the current average response time from service
    final averageResponseTime = _averageResponseTime;
    
    // Calculate average difficulty (simplified - use current recommended difficulty)
    final averageDifficulty = _recommendedDifficulty;
    
    // Update quiz performance in service
    await _service.updateQuizPerformance(
      scorePercentage: quizScore,
      averageResponseTime: averageResponseTime,
      averageDifficulty: averageDifficulty,
    );
    
    // Update local state
    _updateFromService();
    notifyListeners();
    
    return _recommendedDifficulty;
  }
  
  /// Get detailed performance statistics.
  Map<String, dynamic> getPerformanceStats() {
    return {
      'userRating': _userRating,
      'totalQuestionsAnswered': _totalQuestionsAnswered,
      'correctAnswers': _correctAnswers,
      'accuracy': _accuracy,
      'averageResponseTime': _averageResponseTime,
      'recommendedDifficulty': _recommendedDifficulty.name,
      'performanceInsight': _performanceInsight,
      'progressionMilestone': _progressionMilestone,
      'progressToNextLevel': _progressToNextLevel,
      'difficultyLevel': _getDifficultyLevelDescription(),
      'skillCategory': _getSkillCategory(),
    };
  }
  
  /// Get performance history for charts/analytics.
  List<Map<String, dynamic>> getPerformanceHistory() {
    // Return empty list for now - service doesn't have this method
    return [];
  }
  
  /// Reset performance data (for testing or user reset).
  Future<void> resetPerformance() async {
    await _service.resetPerformance();
    _updateFromService();
    notifyListeners();
  }
  
  /// Get difficulty recommendations for different categories.
  Map<String, Difficulty> getCategoryDifficultyRecommendations() {
    // Return current difficulty for all categories for now
    return {
      'general': _recommendedDifficulty,
      'math': _recommendedDifficulty,
      'science': _recommendedDifficulty,
      'language': _recommendedDifficulty,
    };
  }
  
  /// Get learning path suggestions.
  List<String> getLearningPathSuggestions() {
    // Return basic suggestions based on current performance
    final suggestions = <String>[];
    
    if (_accuracy < 0.5) {
      suggestions.add('Focus on easier questions to build confidence');
      suggestions.add('Review basic concepts before moving to advanced topics');
    } else if (_accuracy < 0.8) {
      suggestions.add('Practice with medium difficulty questions');
      suggestions.add('Work on improving response time');
    } else {
      suggestions.add('Challenge yourself with harder questions');
      suggestions.add('Try different question categories');
    }
    
    return suggestions;
  }
  
  /// Update local state from service data.
  void _updateFromService() {
    _userRating = _service.userRating;
    _totalQuestionsAnswered = _service.totalQuestionsAnswered;
    _correctAnswers = _service.correctAnswers;
    _accuracy = _service.accuracy;
    _averageResponseTime = _service.averageResponseTime;
    _recommendedDifficulty = _service.getRecommendedDifficulty();
    
    // Get performance insights from service
    final insights = _service.getPerformanceInsights();
    _performanceInsight = insights['recommendation'] ?? '';
    
    // Get progression milestones
    final progression = _service.getDifficultyProgression();
    if (progression.isNotEmpty) {
      _progressionMilestone = progression.first['title'] ?? '';
      _progressToNextLevel = (progression.first['progress'] as double?) ?? 0.0;
    } else {
      _progressionMilestone = '';
      _progressToNextLevel = 0.0;
    }
  }
  
  /// Get descriptive difficulty level.
  String _getDifficultyLevelDescription() {
    if (_userRating < 1200) return 'Beginner';
    if (_userRating < 1600) return 'Intermediate';
    if (_userRating < 2000) return 'Advanced';
    return 'Expert';
  }
  
  /// Get skill category based on performance.
  String _getSkillCategory() {
    final accuracy = _accuracy;
    final speed = _averageResponseTime;
    
    if (accuracy > 0.8 && speed < 10.0) return 'Fast & Accurate';
    if (accuracy > 0.8) return 'Accurate but Slow';
    if (accuracy > 0.6 && speed < 10.0) return 'Fast but Inaccurate';
    if (accuracy > 0.6) return 'Balanced';
    return 'Needs Practice';
  }
}