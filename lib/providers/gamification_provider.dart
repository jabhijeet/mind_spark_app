import 'package:flutter/foundation.dart';
import '../services/gamification_service.dart';
import '../models/user_progress.dart';

/// Provider for gamification features.
/// Manages user progress, achievements, badges, and streaks.
class GamificationProvider extends ChangeNotifier {
  final GamificationService _service;
  bool _isInitialized = false;
  
  GamificationProvider({required String userId})
    : _service = GamificationService(userId: userId) {
    _initialize();
  }
  
  Future<void> _initialize() async {
    await _service.initialize();
    _isInitialized = true;
    notifyListeners();
  }
  
  /// Update progress after quiz completion.
  /// Should be called from the result screen.
  Future<QuizResultUpdate> updateAfterQuizCompletion({
    required int score,
    required int totalQuestions,
    required int timeTakenSeconds,
    required String? difficulty,
    required String? category,
    required bool isPerfectScore,
  }) async {
    if (!_isInitialized) {
      await _service.initialize();
      _isInitialized = true;
    }
    
    final result = await _service.updateAfterQuizCompletion(
      score: score,
      totalQuestions: totalQuestions,
      timeTakenSeconds: timeTakenSeconds,
      difficulty: difficulty,
      category: category,
      isPerfectScore: isPerfectScore,
    );
    
    notifyListeners();
    return result;
  }
  
  /// Get all achievements with their progress.
  List<AchievementWithProgress> get achievementsWithProgress {
    if (!_isInitialized) return [];
    return _service.getAllAchievementsWithProgress();
  }
  
  /// Get earned badges.
  List<EarnedBadge> get earnedBadges {
    if (!_isInitialized) return [];
    return _service.getEarnedBadges();
  }
  
  /// Get streak information.
  Streak get streak {
    if (!_isInitialized) {
      final now = DateTime.now();
      return Streak(
        currentStreak: 0,
        longestStreak: 0,
        lastActivityDate: now.subtract(const Duration(days: 365)),
      );
    }
    return _service.streak;
  }
  
  /// Get total points.
  int get totalPoints {
    if (!_isInitialized) return 0;
    return _service.totalPoints;
  }
  
  /// Get total quizzes completed.
  int get totalQuizzesCompleted {
    if (!_isInitialized) return 0;
    return _service.totalQuizzesCompleted;
  }
  
  /// Get achievement progress by ID.
  AchievementProgress? getAchievementProgress(String achievementId) {
    if (!_isInitialized) return null;
    return _service.getAchievementProgress(achievementId);
  }
  
  /// Check if user has a specific badge.
  bool hasBadge(String badgeId) {
    if (!_isInitialized) return false;
    return _service.getEarnedBadges().any((earnedBadge) => earnedBadge.badgeId == badgeId);
  }
  
  /// Reset all progress (for testing or user reset).
  Future<void> resetProgress() async {
    await _service.resetProgress();
    notifyListeners();
  }
  
  /// Get completion percentage for all achievements.
  double get overallCompletionPercentage {
    if (!_isInitialized) return 0.0;
    final achievements = achievementsWithProgress;
    if (achievements.isEmpty) return 0.0;
    
    final completedCount = achievements.where((a) => a.isCompleted).length;
    return completedCount / achievements.length;
  }
  
  /// Get next achievement to work towards.
  AchievementWithProgress? get getNextAchievement {
    if (!_isInitialized) return null;
    final achievements = achievementsWithProgress;
    
    // Find first incomplete achievement
    for (final achievement in achievements) {
      if (!achievement.isCompleted) {
        return achievement;
      }
    }
    
    return null;
  }
  
  /// Get recently earned achievements (last 5).
  List<AchievementWithProgress> get recentAchievements {
    if (!_isInitialized) return [];
    final allAchievements = achievementsWithProgress;
    
    // Sort by completed date (most recent first)
    final awardedAchievements = allAchievements
        .where((a) => a.isAwarded)
        .toList()
      ..sort((a, b) {
        final dateA = _service.getAchievementProgress(a.achievement.id)?.completedAt;
        final dateB = _service.getAchievementProgress(b.achievement.id)?.completedAt;
        
        if (dateA == null && dateB == null) return 0;
        if (dateA == null) return 1;
        if (dateB == null) return -1;
        
        return dateB.compareTo(dateA);
      });
    
    return awardedAchievements.take(5).toList();
  }
  
  /// Get achievement statistics.
  Map<String, dynamic> get achievementStats {
    if (!_isInitialized) return {};
    
    final achievements = achievementsWithProgress;
    final total = achievements.length;
    final completed = achievements.where((a) => a.isCompleted).length;
    final awarded = achievements.where((a) => a.isAwarded).length;
    
    return {
      'total': total,
      'completed': completed,
      'awarded': awarded,
      'completionPercentage': total > 0 ? (completed / total * 100).round() : 0,
      'points': totalPoints,
      'streak': streak.currentStreak,
      'maxStreak': streak.longestStreak,
      'totalQuizzes': totalQuizzesCompleted,
    };
  }

  /// Get the user's progress data.
  UserProgress? get userProgress {
    if (!_isInitialized) return null;
    return _service.userProgress;
  }
}