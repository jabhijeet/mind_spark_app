import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mind_spark_app/models/question.dart';
import 'package:mind_spark_app/models/difficulty.dart';

/// Record of a single quiz attempt.
class ResultRecord {
  final int score;
  final int total;
  final DateTime timestamp;
  final String? difficulty;

  const ResultRecord({
    required this.score,
    required this.total,
    required this.timestamp,
    this.difficulty,
  });

  Map<String, dynamic> toJson() => {
        'score': score,
        'total': total,
        'timestamp': timestamp.toIso8601String(),
        'difficulty': difficulty,
      };

  factory ResultRecord.fromJson(Map<String, dynamic> json) => ResultRecord(
        score: json['score'] as int,
        total: json['total'] as int,
        timestamp: DateTime.parse(json['timestamp'] as String),
        difficulty: json['difficulty'] as String?,
      );
}

class QuizStorage {
  static const String _lastScoreKey = 'last_score';
  static const String _totalAttemptsKey = 'total_attempts';
  static const String _resultsHistoryKey = 'results_history';
  static const String _cachedQuestionsKey = 'cached_questions';
  static const String _quizStateKey = 'quiz_state';
  static const int _maxHistoryEntries = 100;

  static Future<void> saveLastResult(int score, int total) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastScoreKey, score);
    await prefs.setInt(_totalAttemptsKey, total);
  }

  static Future<Map<String, int>> loadLastResult() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'score': prefs.getInt(_lastScoreKey) ?? 0,
      'attempts': prefs.getInt(_totalAttemptsKey) ?? 0,
    };
  }

  static Future<void> addResultToHistory(ResultRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_resultsHistoryKey) ?? [];
    history.add(jsonEncode(record.toJson()));
    if (history.length > _maxHistoryEntries) {
      history.removeRange(0, history.length - _maxHistoryEntries);
    }
    await prefs.setStringList(_resultsHistoryKey, history);
  }

  static Future<List<ResultRecord>> loadResultsHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_resultsHistoryKey) ?? [];
    final out = <ResultRecord>[];
    for (final s in raw) {
      try {
        out.add(ResultRecord.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } catch (e) {
        debugPrint('Skipping corrupt history entry: $e');
      }
    }
    return out;
  }

  static Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_resultsHistoryKey);
  }

  static Future<void> saveQuestions(List<Question> questions) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = jsonEncode(questions.map((q) => q.toJson()).toList());
    await prefs.setString(_cachedQuestionsKey, payload);
  }

  static Future<List<Question>> loadCachedQuestions() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = prefs.getString(_cachedQuestionsKey);
    if (payload == null) return [];
    try {
      final list = jsonDecode(payload) as List<dynamic>;
      return list
          .map((e) => Question.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Failed to parse cached questions: $e');
      return [];
    }
  }

  static Future<void> saveQuizState({
    required List<Question> questions,
    required int currentIndex,
    required int score,
    required Map<String, int> answers,
    required Difficulty? selectedDifficulty,
    required bool isTimed,
    required int? remainingTime,
    required int? totalTimeSeconds,
    required int totalElapsedSecondsBeforePause,
    required bool isSubmitted,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final state = {
      'questions': questions.map((q) => q.toJson()).toList(),
      'currentIndex': currentIndex,
      'score': score,
      'answers': answers,
      'selectedDifficulty': selectedDifficulty?.name,
      'isTimed': isTimed,
      'remainingTime': remainingTime,
      'totalTimeSeconds': totalTimeSeconds,
      'totalElapsedSecondsBeforePause': totalElapsedSecondsBeforePause,
      'isSubmitted': isSubmitted,
      'savedAt': DateTime.now().toIso8601String(),
    };
    await prefs.setString(_quizStateKey, jsonEncode(state));
  }

  static Future<Map<String, dynamic>?> loadQuizState() async {
    final prefs = await SharedPreferences.getInstance();
    final payload = prefs.getString(_quizStateKey);
    if (payload == null) return null;
    try {
      return jsonDecode(payload) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('Failed to parse quiz state: $e');
      return null;
    }
  }

  static Future<void> clearQuizState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_quizStateKey);
  }
}
