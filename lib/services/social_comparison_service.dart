import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/social_comparison.dart';

/// Service for anonymous score sharing and social comparison.
class SocialComparisonService {
  static const String _prefsKey = 'social_comparison_data';
  static const String _userIdKey = 'anonymous_user_id';
  static const String _nicknameKey = 'user_nickname';
  static const int _maxLocalEntries = 100;
  static const int _maxDisplayEntries = 50;

  /// Gets or creates an anonymous user ID.
  static Future<String> getAnonymousUserId() async {
    final prefs = await SharedPreferences.getInstance();
    String? userId = prefs.getString(_userIdKey);
    
    if (userId == null || userId.isEmpty) {
      // Generate a new anonymous ID
      userId = _generateAnonymousId();
      await prefs.setString(_userIdKey, userId);
    }
    
    return userId;
  }

  /// Gets the user's nickname (if set).
  static Future<String?> getUserNickname() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_nicknameKey);
  }

  /// Sets the user's nickname.
  static Future<void> setUserNickname(String nickname) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nicknameKey, nickname.trim());
  }

  /// Submits a score for anonymous sharing.
  static Future<void> submitScore({
    required double score,
    required int iqScore,
    required String difficulty,
    required int totalQuestions,
    required int correctAnswers,
    required double timePerQuestion,
  }) async {
    final userId = await getAnonymousUserId();
    final nickname = await getUserNickname();
    
    final comparison = SocialComparison(
      userId: userId,
      nickname: nickname,
      score: score,
      iqScore: iqScore,
      difficulty: difficulty,
      timestamp: DateTime.now(),
      totalQuestions: totalQuestions,
      correctAnswers: correctAnswers,
      timePerQuestion: timePerQuestion,
    );

    // Load existing entries
    final entries = await _loadEntries();
    
    // Add new entry
    entries.add(comparison);
    
    // Keep only the most recent entries
    if (entries.length > _maxLocalEntries) {
      entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      entries.removeRange(_maxLocalEntries, entries.length);
    }
    
    // Save back
    await _saveEntries(entries);
  }

  /// Gets comparison data for display.
  /// Returns list of entries filtered by difficulty (or all if null).
  static Future<List<SocialComparison>> getComparisonData({
    String? difficulty,
    int limit = _maxDisplayEntries,
  }) async {
    final entries = await _loadEntries();
    
    // Filter by difficulty if specified
    List<SocialComparison> filtered = difficulty != null
        ? entries.where((e) => e.difficulty == difficulty).toList()
        : entries;
    
    // Sort by score (descending)
    filtered.sort((a, b) => b.score.compareTo(a.score));
    
    // Apply limit
    if (filtered.length > limit) {
      filtered = filtered.sublist(0, limit);
    }
    
    return filtered;
  }

  /// Gets aggregated statistics.
  static Future<ComparisonStats> getStatistics({String? difficulty}) async {
    final entries = await _loadEntries();
    
    // Filter by difficulty if specified
    List<SocialComparison> filtered = difficulty != null
        ? entries.where((e) => e.difficulty == difficulty).toList()
        : entries;
    
    if (filtered.isEmpty) {
      return ComparisonStats(
        averageScore: 0.0,
        medianScore: 0.0,
        top10Percentile: 0.0,
        bottom10Percentile: 0.0,
        totalParticipants: 0,
        difficultyDistribution: {},
        averageScoreByDifficulty: {},
      );
    }
    
    // Calculate basic statistics
    final scores = filtered.map((e) => e.score).toList()..sort();
    final averageScore = scores.reduce((a, b) => a + b) / scores.length;
    final medianScore = _calculateMedian(scores);
    final top10Percentile = _calculatePercentile(scores, 90);
    final bottom10Percentile = _calculatePercentile(scores, 10);
    
    // Calculate difficulty distribution
    final difficultyDistribution = <String, int>{};
    final averageScoreByDifficulty = <String, double>{};
    final difficultyGroups = <String, List<double>>{};
    
    for (final entry in entries) {
      difficultyDistribution[entry.difficulty] =
          (difficultyDistribution[entry.difficulty] ?? 0) + 1;
      
      difficultyGroups.putIfAbsent(entry.difficulty, () => []);
      difficultyGroups[entry.difficulty]!.add(entry.score);
    }
    
    for (final entry in difficultyGroups.entries) {
      final avg = entry.value.reduce((a, b) => a + b) / entry.value.length;
      averageScoreByDifficulty[entry.key] = avg;
    }
    
    return ComparisonStats(
      averageScore: averageScore,
      medianScore: medianScore,
      top10Percentile: top10Percentile,
      bottom10Percentile: bottom10Percentile,
      totalParticipants: filtered.length,
      difficultyDistribution: difficultyDistribution,
      averageScoreByDifficulty: averageScoreByDifficulty,
    );
  }

  /// Gets the user's position in the leaderboard.
  /// Returns rank (1-based) or null if not found.
  static Future<int?> getUserRank({
    required double score,
    required String difficulty,
  }) async {
    final entries = await getComparisonData(difficulty: difficulty);
    
    // Sort by score descending
    entries.sort((a, b) => b.score.compareTo(a.score));
    
    // Find user's position
    for (int i = 0; i < entries.length; i++) {
      if (entries[i].score <= score) {
        return i + 1; // 1-based rank
      }
    }
    
    return entries.length + 1; // If score is lower than all
  }

  /// Clears all comparison data (for testing or privacy).
  static Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  /// Generates an anonymous ID.
  static String _generateAnonymousId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = DateTime.now().microsecondsSinceEpoch % 1000000;
    return 'user_${timestamp}_$random'.substring(0, 16);
  }

  /// Loads entries from SharedPreferences.
  static Future<List<SocialComparison>> _loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_prefsKey);
    
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    
    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList
          .map((item) => SocialComparison.fromMap(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      // If corrupted, return empty list
      return [];
    }
  }

  /// Saves entries to SharedPreferences.
  static Future<void> _saveEntries(List<SocialComparison> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = entries.map((e) => e.toMap()).toList();
    final jsonString = json.encode(jsonList);
    await prefs.setString(_prefsKey, jsonString);
  }

  /// Calculates median of a sorted list.
  static double _calculateMedian(List<double> sortedList) {
    final length = sortedList.length;
    if (length == 0) return 0.0;
    
    if (length % 2 == 1) {
      return sortedList[length ~/ 2];
    } else {
      return (sortedList[length ~/ 2 - 1] + sortedList[length ~/ 2]) / 2;
    }
  }

  /// Calculates percentile of a sorted list.
  static double _calculatePercentile(List<double> sortedList, int percentile) {
    if (sortedList.isEmpty) return 0.0;
    
    final index = (percentile / 100 * (sortedList.length - 1)).round();
    return sortedList[index.clamp(0, sortedList.length - 1)];
  }
}