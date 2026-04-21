import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/difficulty.dart';

/// Service for adaptive difficulty adjustment based on user performance.
/// Uses an Elo-like rating system to adjust question difficulty.
class AdaptiveDifficultyService {
  static const String _performanceKey = 'adaptive_difficulty_performance';
  
  // Performance tracking
  double _userRating = 1500.0; // Initial Elo-like rating
  int _totalQuestionsAnswered = 0;
  int _correctAnswers = 0;
  double _averageResponseTime = 0.0; // in seconds
  final List<double> _recentScores = []; // Last 10 quiz scores as percentages
  final int _maxRecentScores = 10;
  
  // Difficulty thresholds (Elo rating ranges)
  static const double _easyThreshold = 1200.0;
  static const double _mediumThreshold = 1600.0;
  static const double _hardThreshold = 2000.0;
  
  // Rating adjustment parameters
  static const double _kFactor = 32.0; // How much ratings change per question
  
  double get userRating => _userRating;
  int get totalQuestionsAnswered => _totalQuestionsAnswered;
  int get correctAnswers => _correctAnswers;
  double get accuracy => _totalQuestionsAnswered > 0 
      ? _correctAnswers / _totalQuestionsAnswered 
      : 0.0;
  double get averageResponseTime => _averageResponseTime;
  
  /// Load performance data from storage.
  Future<void> loadPerformance() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final performanceJson = prefs.getString(_performanceKey);
      
      if (performanceJson != null) {
        // Parse performance data (simplified for now)
        final data = performanceJson.split(',');
        if (data.length >= 4) {
          _userRating = double.tryParse(data[0]) ?? 1500.0;
          _totalQuestionsAnswered = int.tryParse(data[1]) ?? 0;
          _correctAnswers = int.tryParse(data[2]) ?? 0;
          _averageResponseTime = double.tryParse(data[3]) ?? 0.0;
          
          // Load recent scores if available
          if (data.length > 4) {
            _recentScores.clear();
            for (int i = 4; i < data.length && i < 4 + _maxRecentScores; i++) {
              final score = double.tryParse(data[i]);
              if (score != null) {
                _recentScores.add(score);
              }
            }
          }
        }
      }
      
      debugPrint('Loaded adaptive difficulty performance: rating=$_userRating, accuracy=$accuracy');
    } catch (e) {
      debugPrint('Failed to load adaptive difficulty performance: $e');
    }
  }
  
  /// Save performance data to storage.
  Future<void> savePerformance() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = [
        _userRating.toString(),
        _totalQuestionsAnswered.toString(),
        _correctAnswers.toString(),
        _averageResponseTime.toString(),
        ..._recentScores.map((s) => s.toString()),
      ].join(',');
      
      await prefs.setString(_performanceKey, data);
      debugPrint('Saved adaptive difficulty performance');
    } catch (e) {
      debugPrint('Failed to save adaptive difficulty performance: $e');
    }
  }
  
  /// Update performance after answering a question.
  /// Returns the new recommended difficulty.
  Future<Difficulty> updatePerformance({
    required Difficulty questionDifficulty,
    required bool isCorrect,
    required double responseTimeSeconds, // Time taken to answer
  }) async {
    await loadPerformance();
    
    // Update basic statistics
    _totalQuestionsAnswered++;
    if (isCorrect) {
      _correctAnswers++;
    }
    
    // Update average response time (moving average)
    if (_totalQuestionsAnswered == 1) {
      _averageResponseTime = responseTimeSeconds;
    } else {
      _averageResponseTime = (_averageResponseTime * 0.7) + (responseTimeSeconds * 0.3);
    }
    
    // Update Elo-like rating
    _updateRating(questionDifficulty, isCorrect);
    
    // Save updated performance
    await savePerformance();
    
    // Return recommended difficulty for next question
    return getRecommendedDifficulty();
  }
  
  /// Update performance after completing a quiz.
  /// Returns the new recommended difficulty for future quizzes.
  Future<Difficulty> updateQuizPerformance({
    required double scorePercentage, // 0.0 to 1.0
    required double averageResponseTime,
    required Difficulty averageDifficulty,
  }) async {
    await loadPerformance();
    
    // Add to recent scores
    _recentScores.add(scorePercentage);
    if (_recentScores.length > _maxRecentScores) {
      _recentScores.removeAt(0);
    }
    
    // Update average response time
    if (_totalQuestionsAnswered == 0) {
      _averageResponseTime = averageResponseTime;
    } else {
      _averageResponseTime = (_averageResponseTime * 0.8) + (averageResponseTime * 0.2);
    }
    
    // Adjust rating based on overall quiz performance
    final performanceFactor = scorePercentage; // 0.0 to 1.0
    final expectedPerformance = _getExpectedPerformance(averageDifficulty);
    final performanceDelta = performanceFactor - expectedPerformance;
    
    // Adjust rating (more weight for quiz completion)
    _userRating += performanceDelta * _kFactor * 5;
    
    // Clamp rating to reasonable bounds
    _userRating = _userRating.clamp(800.0, 2500.0);
    
    await savePerformance();
    
    return getRecommendedDifficulty();
  }
  
  /// Get the recommended difficulty based on current performance.
  Difficulty getRecommendedDifficulty() {
    if (_userRating < _easyThreshold) {
      return Difficulty.easy;
    } else if (_userRating < _mediumThreshold) {
      return Difficulty.medium;
    } else {
      return Difficulty.hard;
    }
  }
  
  /// Get the expected performance (0.0 to 1.0) for a given difficulty.
  double _getExpectedPerformance(Difficulty difficulty) {
    final difficultyRating = _getDifficultyRating(difficulty);
    final ratingDifference = difficultyRating - _userRating;
    
    // Elo expected score formula: 1 / (1 + 10^(ratingDifference/400))
    final expectedScore = 1.0 / (1.0 + pow(10, ratingDifference / 400.0));
    
    return expectedScore;
  }
  
  /// Get the rating value for a difficulty level.
  double _getDifficultyRating(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return 1000.0;
      case Difficulty.medium:
        return 1500.0;
      case Difficulty.hard:
        return 2000.0;
    }
  }
  
  /// Update Elo-like rating based on question outcome.
  void _updateRating(Difficulty questionDifficulty, bool isCorrect) {
    final expectedPerformance = _getExpectedPerformance(questionDifficulty);
    final actualPerformance = isCorrect ? 1.0 : 0.0;
    final performanceDelta = actualPerformance - expectedPerformance;
    
    // Adjust rating
    _userRating += performanceDelta * _kFactor;
    
    // Clamp rating to reasonable bounds
    _userRating = _userRating.clamp(800.0, 2500.0);
  }
  
  /// Get performance insights and recommendations.
  Map<String, dynamic> getPerformanceInsights() {
    final recommendedDifficulty = getRecommendedDifficulty();
    final recentAverage = _recentScores.isNotEmpty
        ? _recentScores.reduce((a, b) => a + b) / _recentScores.length
        : 0.0;
    
    String getPerformanceLevel() {
      if (_userRating >= _hardThreshold) return 'Advanced';
      if (_userRating >= _mediumThreshold) return 'Intermediate';
      return 'Beginner';
    }
    
    String getRecommendation() {
      if (accuracy < 0.3) {
        return 'Try easier questions to build confidence';
      } else if (accuracy > 0.8 && _averageResponseTime < 15.0) {
        return 'You\'re ready for more challenging questions';
      } else if (recentAverage > 0.7) {
        return 'Great consistency! Keep up the good work';
      } else {
        return 'Practice makes perfect. Keep going!';
      }
    }
    
    return {
      'rating': _userRating.round(),
      'accuracy': (accuracy * 100).toStringAsFixed(1),
      'totalQuestions': _totalQuestionsAnswered,
      'averageTime': _averageResponseTime.toStringAsFixed(1),
      'recentAverage': (recentAverage * 100).toStringAsFixed(1),
      'performanceLevel': getPerformanceLevel(),
      'recommendedDifficulty': recommendedDifficulty.label,
      'recommendation': getRecommendation(),
      'skillProgress': _calculateSkillProgress(),
    };
  }
  
  /// Calculate skill progress as a percentage (0-100).
  double _calculateSkillProgress() {
    // Progress from beginner (800) to expert (2500)
    const minRating = 800.0;
    const maxRating = 2500.0;
    
    final progress = (_userRating - minRating) / (maxRating - minRating);
    return progress.clamp(0.0, 1.0) * 100.0;
  }
  
  /// Reset all performance data.
  Future<void> resetPerformance() async {
    _userRating = 1500.0;
    _totalQuestionsAnswered = 0;
    _correctAnswers = 0;
    _averageResponseTime = 0.0;
    _recentScores.clear();
    
    await savePerformance();
    debugPrint('Reset adaptive difficulty performance');
  }
  
  /// Get difficulty progression plan.
  /// Returns a list of milestones to reach the next difficulty level.
  List<Map<String, dynamic>> getDifficultyProgression() {
    final currentDifficulty = getRecommendedDifficulty();
    final nextDifficulty = _getNextDifficulty(currentDifficulty);
    final ratingToNext = _getRatingForDifficulty(nextDifficulty) - _userRating;
    
    final milestones = <Map<String, dynamic>>[];
    
    if (nextDifficulty == currentDifficulty) {
      milestones.add({
        'title': 'Master Current Level',
        'description': 'Maintain accuracy above 80% on ${currentDifficulty.label} questions',
        'progress': accuracy * 100,
        'target': 80.0,
        'completed': accuracy >= 0.8,
      });
    } else {
      final progressPercentage = _calculateSkillProgress();
      final targetPercentage = _getProgressPercentageForDifficulty(nextDifficulty);
      
      milestones.add({
        'title': 'Reach ${nextDifficulty.label} Level',
        'description': 'Increase your skill rating by ${ratingToNext.round()} points to ${_getRatingForDifficulty(nextDifficulty).round()}',
        'progress': progressPercentage,
        'target': targetPercentage,
        'completed': progressPercentage >= targetPercentage,
      });
      
      milestones.add({
        'title': 'Improve Accuracy',
        'description': 'Achieve at least 70% accuracy on current difficulty',
        'progress': accuracy * 100,
        'target': 70.0,
        'completed': accuracy >= 0.7,
      });
      
      milestones.add({
        'title': 'Speed Improvement',
        'description': 'Answer questions within 30 seconds on average',
        'progress': max(0.0, 60.0 - _averageResponseTime),
        'target': 30.0,
        'completed': _averageResponseTime <= 30.0,
      });
    }
    
    return milestones;
  }
  
  Difficulty _getNextDifficulty(Difficulty current) {
    switch (current) {
      case Difficulty.easy:
        return Difficulty.medium;
      case Difficulty.medium:
        return Difficulty.hard;
      case Difficulty.hard:
        return Difficulty.hard; // Already at highest
    }
  }
  
  double _getRatingForDifficulty(Difficulty difficulty) {
    switch (difficulty) {
      case Difficulty.easy:
        return _easyThreshold;
      case Difficulty.medium:
        return _mediumThreshold;
      case Difficulty.hard:
        return _hardThreshold;
    }
  }
  
  double _getProgressPercentageForDifficulty(Difficulty difficulty) {
    const minRating = 800.0;
    const maxRating = 2500.0;
    
    final targetRating = _getRatingForDifficulty(difficulty);
    final progress = (targetRating - minRating) / (maxRating - minRating);
    return progress.clamp(0.0, 1.0) * 100.0;
  }
}