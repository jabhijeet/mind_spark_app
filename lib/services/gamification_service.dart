import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/achievement.dart';
import '../models/badge.dart';
import '../models/user_progress.dart';

/// Service for managing gamification features (achievements, badges, streaks).
/// Handles loading, saving, and updating user progress.
class GamificationService {
  static const String _progressKey = 'user_progress';
  
  final String userId;
  UserProgress _userProgress;
  bool _isInitialized = false;
  
  UserProgress get userProgress => _userProgress;
  
  /// Create a gamification service for a specific user.
  GamificationService({required this.userId}) : _userProgress = UserProgress.initial(userId);
  
  /// Initialize the service by loading progress from storage.
  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      await _loadProgress();
      _isInitialized = true;
      debugPrint('GamificationService initialized with ${_userProgress.achievementProgress.length} achievements');
    } catch (e) {
      debugPrint('Failed to initialize GamificationService: $e');
      // Use initial progress as fallback
      _userProgress = UserProgress.initial(userId);
      _isInitialized = true;
    }
  }
  
  /// Load user progress from SharedPreferences.
  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final progressJson = prefs.getString(_progressKey);
    
    if (progressJson != null) {
      try {
        // Parse JSON string to map
        final progressMap = json.decode(progressJson) as Map<String, dynamic>;
        _userProgress = UserProgress.fromMap(progressMap);
        debugPrint('Loaded user progress from storage');
      } catch (e) {
        debugPrint('Error parsing user progress: $e');
        _userProgress = UserProgress.initial(userId);
      }
    } else {
      debugPrint('No saved progress found, using initial progress');
      _userProgress = UserProgress.initial(userId);
    }
  }
  
  /// Save user progress to SharedPreferences.
  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final progressMap = _userProgress.toMap();
      // Convert map to JSON string
      final progressJson = json.encode(progressMap);
      await prefs.setString(_progressKey, progressJson);
      debugPrint('Saved user progress to storage');
    } catch (e) {
      debugPrint('Error saving user progress: $e');
    }
  }
  
  /// Update progress after a quiz completion.
  /// Returns list of newly earned achievements and badges.
  Future<QuizResultUpdate> updateAfterQuizCompletion({
    required int score,
    required int totalQuestions,
    required int timeTakenSeconds,
    required String? difficulty,
    required String? category,
    required bool isPerfectScore,
  }) async {
    await initialize();
    
    final newAchievements = <Achievement>[];
    final newBadges = <Badge>[];
    final now = DateTime.now();
    
    // Update streak
    final (updatedStreak, streakExtended) = _userProgress.streak.updateForActivity(now);
    if (streakExtended) {
      debugPrint('Streak extended to ${updatedStreak.currentStreak} days');
    }
    
    // Update quiz completion count
    final updatedTotalQuizzesCompleted = _userProgress.totalQuizzesCompleted + 1;
    final updatedTotalCorrectAnswers = _userProgress.totalCorrectAnswers + score;
    final updatedTotalTimeSpentSeconds = _userProgress.totalTimeSpentSeconds + timeTakenSeconds;
    
    // Update points
    final pointsEarned = score * 10; // 10 points per correct answer
    final updatedTotalPoints = _userProgress.totalPoints + pointsEarned;
    
    // Update achievement progress
    final updatedAchievementProgress = Map<String, AchievementProgress>.from(_userProgress.achievementProgress);
    
    // Update quiz completion achievements
    _updateAchievementProgress(updatedAchievementProgress, 'first_quiz', 1, now);
    _updateAchievementProgress(updatedAchievementProgress, 'quiz_novice', 1, now);
    _updateAchievementProgress(updatedAchievementProgress, 'quiz_expert', 1, now);
    _updateAchievementProgress(updatedAchievementProgress, 'quiz_master', 1, now);
    
    // Update perfect score achievement
    if (isPerfectScore) {
      _updateAchievementProgress(updatedAchievementProgress, 'first_perfect', 1, now);
      _updateAchievementProgress(updatedAchievementProgress, 'perfect_streak', 1, now);
    }
    
    // Update streak achievements
    if (streakExtended) {
      _updateAchievementProgress(updatedAchievementProgress, 'three_day_streak', 1, now);
      _updateAchievementProgress(updatedAchievementProgress, 'seven_day_streak', 1, now);
      _updateAchievementProgress(updatedAchievementProgress, 'thirty_day_streak', 1, now);
    }
    
    // Update speed achievement if time was tracked
    if (timeTakenSeconds > 0) {
      final minutes = timeTakenSeconds / 60.0;
      if (minutes <= 2.0) {
        _updateAchievementProgress(updatedAchievementProgress, 'speed_demon', 1, now);
      }
    }
    
    // Update difficulty achievements if applicable
    if (difficulty != null) {
      switch (difficulty.toLowerCase()) {
        case 'easy':
          _updateAchievementProgress(updatedAchievementProgress, 'easy_complete', 1, now);
          break;
        case 'medium':
          _updateAchievementProgress(updatedAchievementProgress, 'medium_complete', 1, now);
          break;
        case 'hard':
          _updateAchievementProgress(updatedAchievementProgress, 'hard_complete', 1, now);
          break;
      }
      // Update difficulty master achievement (count unique difficulties)
      // This would require tracking which difficulties have been completed
    }
    
    // Update category achievements if applicable
    if (category != null) {
      // Update category-specific achievements
      if (category.toLowerCase().contains('logic')) {
        _updateAchievementProgress(updatedAchievementProgress, 'logic_expert', score, now);
      }
      if (category.toLowerCase().contains('math') || category.toLowerCase().contains('quantitative')) {
        _updateAchievementProgress(updatedAchievementProgress, 'math_whiz', score, now);
      }
    }
    
    // Update point milestones
    _updateAchievementProgress(updatedAchievementProgress, 'hundred_points', pointsEarned, now);
    _updateAchievementProgress(updatedAchievementProgress, 'thousand_points', pointsEarned, now);
    
    // Update consistency achievement (quiz completion count)
    _updateAchievementProgress(updatedAchievementProgress, 'consistency_king', 1, now);
    
    // Create updated user progress
    _userProgress = _userProgress.copyWith(
      totalPoints: updatedTotalPoints,
      totalQuizzesCompleted: updatedTotalQuizzesCompleted,
      totalCorrectAnswers: updatedTotalCorrectAnswers,
      totalTimeSpentSeconds: updatedTotalTimeSpentSeconds,
      streak: updatedStreak,
      achievementProgress: updatedAchievementProgress,
      lastUpdated: now,
    );
    
    // Check for newly completed achievements
    for (final achievement in Achievements.getAll()) {
      final progress = _userProgress.getAchievementProgress(achievement.id);
      if (progress != null && progress.isCompleted) {
        // Check if this achievement was just completed (completedAt is recent)
        if (progress.completedAt != null && 
            progress.completedAt!.isAfter(now.subtract(const Duration(seconds: 10)))) {
          newAchievements.add(achievement);
          debugPrint('New achievement earned: ${achievement.title}');
          
          // Check for associated badges
          final badges = Badges.findByAchievementId(achievement.id);
          for (final badge in badges) {
            if (!_userProgress.hasBadge(badge.id)) {
              // Create earned badge entry
              final earnedBadge = EarnedBadge(
                badgeId: badge.id,
                earnedAt: now,
                isNew: true,
              );
              final updatedEarnedBadges = Map<String, EarnedBadge>.from(_userProgress.earnedBadges);
              updatedEarnedBadges[badge.id] = earnedBadge;
              _userProgress = _userProgress.copyWith(earnedBadges: updatedEarnedBadges);
              newBadges.add(badge);
              debugPrint('New badge earned: ${badge.name}');
            }
          }
        }
      }
    }
    
    // Save progress
    await _saveProgress();
    
    return QuizResultUpdate(
      newAchievements: newAchievements,
      newBadges: newBadges,
      streakExtended: streakExtended,
      pointsEarned: pointsEarned,
      totalPoints: _userProgress.totalPoints,
      currentStreak: _userProgress.streak.currentStreak,
    );
  }
  
  /// Helper method to update achievement progress
  void _updateAchievementProgress(
    Map<String, AchievementProgress> progressMap,
    String achievementId,
    int incrementAmount,
    DateTime timestamp,
  ) {
    final currentProgress = progressMap[achievementId];
    if (currentProgress != null) {
      progressMap[achievementId] = currentProgress.increment(incrementAmount, timestamp);
    }
  }
  
  /// Get achievement progress by ID.
  AchievementProgress? getAchievementProgress(String achievementId) {
    return _userProgress.getAchievementProgress(achievementId);
  }
  
  /// Get all achievements with their progress.
  List<AchievementWithProgress> getAllAchievementsWithProgress() {
    final result = <AchievementWithProgress>[];
    for (final achievement in Achievements.getAll()) {
      final progress = _userProgress.getAchievementProgress(achievement.id);
      if (progress != null) {
        result.add(AchievementWithProgress(
          achievement: achievement,
          progress: progress,
        ));
      }
    }
    return result;
  }
  
  /// Get all earned badges.
  List<EarnedBadge> getEarnedBadges() {
    return _userProgress.earnedBadges.values.toList();
  }
  
  /// Get streak information.
  Streak get streak => _userProgress.streak;
  
  /// Get total points.
  int get totalPoints => _userProgress.totalPoints;
  
  /// Get total quizzes completed.
  int get totalQuizzesCompleted => _userProgress.totalQuizzesCompleted;
  
  /// Reset all progress (for testing or user reset).
  Future<void> resetProgress() async {
    _userProgress = UserProgress.initial(userId);
    await _saveProgress();
    debugPrint('User progress reset to initial state');
  }
}

/// Result of updating progress after a quiz.
class QuizResultUpdate {
  final List<Achievement> newAchievements;
  final List<Badge> newBadges;
  final bool streakExtended;
  final int pointsEarned;
  final int totalPoints;
  final int currentStreak;
  
  QuizResultUpdate({
    required this.newAchievements,
    required this.newBadges,
    required this.streakExtended,
    required this.pointsEarned,
    required this.totalPoints,
    required this.currentStreak,
  });
  
  bool get hasNewRewards => newAchievements.isNotEmpty || newBadges.isNotEmpty;
}