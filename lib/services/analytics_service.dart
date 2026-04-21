import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/difficulty.dart';

/// Analytics service for tracking user performance and progress over time.
class AnalyticsService {
  static const String _analyticsKey = 'user_analytics';
  static const String _sessionHistoryKey = 'session_history';
  static const int _maxSessions = 100; // Keep last 100 sessions
  
  // Analytics data structure
  Map<String, dynamic> _analytics = {
    'totalSessions': 0,
    'totalQuestionsAnswered': 0,
    'totalCorrectAnswers': 0,
    'totalTimeSpent': 0, // in seconds
    'averageAccuracy': 0.0,
    'averageResponseTime': 0.0,
    'bestScore': 0.0,
    'worstScore': 0.0,
    'streakDays': 0,
    'lastSessionDate': null,
    'categoryPerformance': {}, // Map of category -> performance stats
    'difficultyPerformance': {}, // Map of difficulty -> performance stats
    'weeklyProgress': [], // Last 8 weeks of progress
    'monthlyProgress': [], // Last 12 months of progress
  };
  
  List<Map<String, dynamic>> _sessionHistory = [];
  
  /// Load analytics data from storage.
  Future<void> loadAnalytics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load main analytics
      final analyticsJson = prefs.getString(_analyticsKey);
      if (analyticsJson != null) {
        _analytics = Map<String, dynamic>.from(jsonDecode(analyticsJson));
      }
      
      // Load session history
      final historyJson = prefs.getString(_sessionHistoryKey);
      if (historyJson != null) {
        final List<dynamic> historyList = jsonDecode(historyJson);
        _sessionHistory = historyList.map((item) => Map<String, dynamic>.from(item)).toList();
      }
    } catch (e) {
      debugPrint('Error loading analytics: $e');
    }
  }
  
  /// Save analytics data to storage.
  Future<void> saveAnalytics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_analyticsKey, jsonEncode(_analytics));
      await prefs.setString(_sessionHistoryKey, jsonEncode(_sessionHistory));
    } catch (e) {
      debugPrint('Error saving analytics: $e');
    }
  }
  
  /// Record a quiz session.
  Future<void> recordSession({
    required int questionsAnswered,
    required int correctAnswers,
    required int timeSpentSeconds,
    required List<String> categories,
    required Map<Difficulty, int> difficultyBreakdown,
    required double scorePercentage,
    required DateTime sessionDate,
  }) async {
    // Update session history
    final sessionData = {
      'date': sessionDate.toIso8601String(),
      'questionsAnswered': questionsAnswered,
      'correctAnswers': correctAnswers,
      'timeSpentSeconds': timeSpentSeconds,
      'scorePercentage': scorePercentage,
      'categories': categories,
      'difficultyBreakdown': difficultyBreakdown.map((key, value) => MapEntry(key.name, value)),
      'accuracy': correctAnswers / questionsAnswered,
      'averageTimePerQuestion': timeSpentSeconds / questionsAnswered,
    };
    
    _sessionHistory.insert(0, sessionData);
    
    // Keep only last _maxSessions
    if (_sessionHistory.length > _maxSessions) {
      _sessionHistory = _sessionHistory.sublist(0, _maxSessions);
    }
    
    // Update analytics
    _analytics['totalSessions'] = (_analytics['totalSessions'] as int) + 1;
    _analytics['totalQuestionsAnswered'] = (_analytics['totalQuestionsAnswered'] as int) + questionsAnswered;
    _analytics['totalCorrectAnswers'] = (_analytics['totalCorrectAnswers'] as int) + correctAnswers;
    _analytics['totalTimeSpent'] = (_analytics['totalTimeSpent'] as int) + timeSpentSeconds;
    
    // Update average accuracy
    final totalSessions = _analytics['totalSessions'] as int;
    final newAccuracy = correctAnswers / questionsAnswered;
    final currentAvgAccuracy = _analytics['averageAccuracy'] as double;
    _analytics['averageAccuracy'] = ((currentAvgAccuracy * (totalSessions - 1)) + newAccuracy) / totalSessions;
    
    // Update best/worst score
    if (scorePercentage > (_analytics['bestScore'] as double)) {
      _analytics['bestScore'] = scorePercentage;
    }
    if (_analytics['totalSessions'] == 1 || scorePercentage < (_analytics['worstScore'] as double)) {
      _analytics['worstScore'] = scorePercentage;
    }
    
    // Update streak
    _updateStreak(sessionDate);
    
    // Update category performance
    _updateCategoryPerformance(categories, correctAnswers, questionsAnswered);
    
    // Update difficulty performance
    _updateDifficultyPerformance(difficultyBreakdown);
    
    // Update weekly/monthly progress
    _updateProgressTrends(sessionDate, scorePercentage);
    
    // Update last session date
    _analytics['lastSessionDate'] = sessionDate.toIso8601String();
    
    // Save to storage
    await saveAnalytics();
  }
  
  /// Update streak tracking.
  void _updateStreak(DateTime sessionDate) {
    final lastSessionDateStr = _analytics['lastSessionDate'] as String?;
    if (lastSessionDateStr == null) {
      _analytics['streakDays'] = 1;
      return;
    }
    
    final lastSessionDate = DateTime.parse(lastSessionDateStr);
    final difference = sessionDate.difference(lastSessionDate);
    
    if (difference.inDays == 1) {
      // Consecutive day
      _analytics['streakDays'] = (_analytics['streakDays'] as int) + 1;
    } else if (difference.inDays > 1) {
      // Streak broken
      _analytics['streakDays'] = 1;
    }
    // Same day - streak unchanged
  }
  
  /// Update category performance tracking.
  void _updateCategoryPerformance(List<String> categories, int correct, int total) {
    final categoryPerformance = Map<String, dynamic>.from(_analytics['categoryPerformance'] ?? {});
    
    for (final category in categories) {
      if (!categoryPerformance.containsKey(category)) {
        categoryPerformance[category] = {
          'totalQuestions': 0,
          'correctAnswers': 0,
          'accuracy': 0.0,
        };
      }
      
      final catData = Map<String, dynamic>.from(categoryPerformance[category]);
      final questionsPerCategory = total ~/ categories.length; // Rough estimate
      final correctPerCategory = correct ~/ categories.length;
      
      catData['totalQuestions'] = (catData['totalQuestions'] as int) + questionsPerCategory;
      catData['correctAnswers'] = (catData['correctAnswers'] as int) + correctPerCategory;
      catData['accuracy'] = catData['correctAnswers'] / catData['totalQuestions'];
      
      categoryPerformance[category] = catData;
    }
    
    _analytics['categoryPerformance'] = categoryPerformance;
  }
  
  /// Update difficulty performance tracking.
  void _updateDifficultyPerformance(Map<Difficulty, int> difficultyBreakdown) {
    final difficultyPerformance = Map<String, dynamic>.from(_analytics['difficultyPerformance'] ?? {});
    
    difficultyBreakdown.forEach((difficulty, count) {
      final diffName = difficulty.name;
      if (!difficultyPerformance.containsKey(diffName)) {
        difficultyPerformance[diffName] = {
          'totalQuestions': 0,
          'correctAnswers': 0,
          'accuracy': 0.0,
        };
      }
      
      final diffData = Map<String, dynamic>.from(difficultyPerformance[diffName]);
      // For simplicity, assume 50% accuracy for each difficulty (would need actual per-question tracking)
      diffData['totalQuestions'] = (diffData['totalQuestions'] as int) + count;
      diffData['correctAnswers'] = (diffData['correctAnswers'] as int) + (count ~/ 2);
      diffData['accuracy'] = diffData['correctAnswers'] / diffData['totalQuestions'];
      
      difficultyPerformance[diffName] = diffData;
    });
    
    _analytics['difficultyPerformance'] = difficultyPerformance;
  }
  
  /// Update progress trends for weekly/monthly charts.
  void _updateProgressTrends(DateTime sessionDate, double scorePercentage) {
    final weekKey = '${sessionDate.year}-W${sessionDate.weekNumber}';
    final monthKey = '${sessionDate.year}-${sessionDate.month.toString().padLeft(2, '0')}';
    
    // Update weekly progress
    var weeklyProgress = List<Map<String, dynamic>>.from(_analytics['weeklyProgress'] ?? []);
    _updateProgressEntry(weeklyProgress, weekKey, scorePercentage, sessionDate);
    
    // Keep only last 8 weeks
    if (weeklyProgress.length > 8) {
      weeklyProgress = weeklyProgress.sublist(weeklyProgress.length - 8);
    }
    _analytics['weeklyProgress'] = weeklyProgress;
    
    // Update monthly progress
    var monthlyProgress = List<Map<String, dynamic>>.from(_analytics['monthlyProgress'] ?? []);
    _updateProgressEntry(monthlyProgress, monthKey, scorePercentage, sessionDate);
    
    // Keep only last 12 months
    if (monthlyProgress.length > 12) {
      monthlyProgress = monthlyProgress.sublist(monthlyProgress.length - 12);
    }
    _analytics['monthlyProgress'] = monthlyProgress;
  }
  
  /// Helper to update a progress entry.
  void _updateProgressEntry(
    List<Map<String, dynamic>> progressList,
    String key,
    double score,
    DateTime date,
  ) {
    final existingIndex = progressList.indexWhere((entry) => entry['period'] == key);
    
    if (existingIndex >= 0) {
      final entry = Map<String, dynamic>.from(progressList[existingIndex]);
      final count = entry['count'] as int;
      final avgScore = entry['averageScore'] as double;
      
      // Update average score
      entry['averageScore'] = ((avgScore * count) + score) / (count + 1);
      entry['count'] = count + 1;
      entry['lastDate'] = date.toIso8601String();
      
      progressList[existingIndex] = entry;
    } else {
      progressList.add({
        'period': key,
        'averageScore': score,
        'count': 1,
        'firstDate': date.toIso8601String(),
        'lastDate': date.toIso8601String(),
      });
    }
  }
  
  /// Get comprehensive analytics report.
  Map<String, dynamic> getAnalyticsReport() {
    return Map.from(_analytics);
  }
  
  /// Get session history.
  List<Map<String, dynamic>> getSessionHistory() {
    return List.from(_sessionHistory);
  }
  
  /// Get performance by category.
  Map<String, Map<String, dynamic>> getCategoryPerformance() {
    final categoryPerformance = Map<String, dynamic>.from(_analytics['categoryPerformance'] ?? {});
    return categoryPerformance.map((key, value) => MapEntry(key, Map<String, dynamic>.from(value)));
  }
  
  /// Get performance by difficulty.
  Map<String, Map<String, dynamic>> getDifficultyPerformance() {
    final difficultyPerformance = Map<String, dynamic>.from(_analytics['difficultyPerformance'] ?? {});
    return difficultyPerformance.map((key, value) => MapEntry(key, Map<String, dynamic>.from(value)));
  }
  
  /// Get weekly progress data for charts.
  List<Map<String, dynamic>> getWeeklyProgress() {
    return List<Map<String, dynamic>>.from(_analytics['weeklyProgress'] ?? []);
  }
  
  /// Get monthly progress data for charts.
  List<Map<String, dynamic>> getMonthlyProgress() {
    return List<Map<String, dynamic>>.from(_analytics['monthlyProgress'] ?? []);
  }
  
  /// Get streak information.
  Map<String, dynamic> getStreakInfo() {
    return {
      'currentStreak': _analytics['streakDays'] as int,
      'longestStreak': _analytics['longestStreak'] ?? _analytics['streakDays'],
      'lastSessionDate': _analytics['lastSessionDate'],
    };
  }
  
  /// Get insights and recommendations based on analytics.
  List<String> getPerformanceInsights() {
    final insights = <String>[];
    final accuracy = _analytics['averageAccuracy'] as double;
    final totalSessions = _analytics['totalSessions'] as int;
    final streak = _analytics['streakDays'] as int;
    
    if (totalSessions == 0) {
      insights.add('Start your first quiz to begin tracking your progress!');
      return insights;
    }
    
    if (accuracy < 0.5) {
      insights.add('Focus on improving accuracy - try easier difficulty levels first.');
    } else if (accuracy < 0.7) {
      insights.add('Good progress! Keep practicing to reach 70% accuracy.');
    } else if (accuracy < 0.85) {
      insights.add('Excellent accuracy! Consider trying more challenging questions.');
    } else {
      insights.add('Outstanding performance! You\'re mastering the material.');
    }
    
    if (streak >= 7) {
      insights.add('Amazing $streak-day streak! Consistency is key to improvement.');
    } else if (streak >= 3) {
      insights.add('Great $streak-day streak! Keep the momentum going.');
    }
    
    // Category-specific insights
    final categoryPerf = getCategoryPerformance();
    if (categoryPerf.isNotEmpty) {
      final weakestCategory = categoryPerf.entries.reduce((a, b) => 
        (a.value['accuracy'] as double) < (b.value['accuracy'] as double) ? a : b
      );
      final strongestCategory = categoryPerf.entries.reduce((a, b) => 
        (a.value['accuracy'] as double) > (b.value['accuracy'] as double) ? a : b
      );
      
      insights.add('Your strongest area is ${strongestCategory.key} (${(strongestCategory.value['accuracy'] * 100).toStringAsFixed(0)}% accuracy).');
      insights.add('Focus more on ${weakestCategory.key} to improve overall performance.');
    }
    
    return insights;
  }
  
  /// Reset all analytics data.
  Future<void> resetAnalytics() async {
    _analytics = {
      'totalSessions': 0,
      'totalQuestionsAnswered': 0,
      'totalCorrectAnswers': 0,
      'totalTimeSpent': 0,
      'averageAccuracy': 0.0,
      'averageResponseTime': 0.0,
      'bestScore': 0.0,
      'worstScore': 0.0,
      'streakDays': 0,
      'lastSessionDate': null,
      'categoryPerformance': {},
      'difficultyPerformance': {},
      'weeklyProgress': [],
      'monthlyProgress': [],
    };
    
    _sessionHistory.clear();
    await saveAnalytics();
  }
}

/// Extension to get week number from DateTime.
extension DateTimeExtension on DateTime {
  int get weekNumber {
    final date = DateTime(year, month, day);
    final weekYearStart = DateTime(year, 1, 1);
    final days = date.difference(weekYearStart).inDays;
    return ((days + weekYearStart.weekday + 6) / 7).floor();
  }
}