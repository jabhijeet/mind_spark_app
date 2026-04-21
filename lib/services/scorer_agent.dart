import 'package:flutter/foundation.dart' as foundation;
import '../models/category.dart' as models;
import '../services/iq_calculator.dart';
import '../services/irt_scoring_service.dart';
import 'agent_interfaces.dart';
import 'evaluation_service.dart';

/// Local scorer. No LLM, no ad-hoc time/age adjustments.
///
/// Strategy:
///   * With ≥3 evaluations of mixed difficulty, compute an IRT ability
///     estimate and map it to an IQ-scale score.
///   * Otherwise fall back to the classical % -> z -> IQ mapping.
class ScorerAgentImpl implements ScorerAgent {
  static const String _id = 'scorer_agent_impl';
  static const String _name = 'Scorer Agent';
  static const String _description =
      'Calculates IQ scores and percentiles locally using IRT when possible.';

  static const int _minIrtResponses = 3;

  bool _isActive = false;

  @override
  String get id => _id;
  @override
  String get name => _name;
  @override
  String get description => _description;
  @override
  bool get isActive => _isActive;

  @override
  Future<void> initialize() async {
    _isActive = true;
  }

  @override
  Future<void> dispose() async {
    _isActive = false;
  }

  @override
  Future<int?> calculateIQScore({
    required int rawScore,
    required int maxScore,
    required List<EvaluationResult> evaluationResults,
    int? userAge,
  }) async {
    if (!_isActive || maxScore <= 0) return null;

    try {
      if (_hasEnoughIrtSignal(evaluationResults)) {
        final irtResponses = evaluationResults
            .map((r) => IRTResponse(
                  difficulty: r.questionDifficulty.name,
                  correct: r.correct,
                  category: r.category?.name,
                ))
            .toList();
        return IQCalculator.calculateIQIRT(irtResponses);
      }

      // Item-weighted CTT fallback honours per-item difficulty.
      if (evaluationResults.isNotEmpty) {
        return IQCalculator.calculateIQWeighted(
          evaluationResults
              .map((r) => (
                    difficulty: r.questionDifficulty.name,
                    correct: r.correct,
                  ))
              .toList(),
        );
      }

      return IQCalculator.calculateIQ(rawScore: rawScore, maxScore: maxScore);
    } catch (e) {
      foundation.debugPrint('Error calculating IQ score: $e');
      return null;
    }
  }

  bool _hasEnoughIrtSignal(List<EvaluationResult> results) {
    if (results.length < _minIrtResponses) return false;
    final distinctDifficulties = results.map((r) => r.questionDifficulty).toSet();
    return distinctDifficulties.length >= 2;
  }

  @override
  Future<double> calculatePercentile(int iqScore) async {
    if (!_isActive) return 50.0;
    return IQCalculator.calculatePercentile(iqScore);
  }

  @override
  Future<String> getInterpretation(int iqScore) async =>
      _isActive ? IQCalculator.interpretIQ(iqScore) : 'Unavailable';

  @override
  Future<String> getDescription(int iqScore) async =>
      _isActive ? IQCalculator.getIQDescription(iqScore) : 'Unavailable';

  @override
  Future<PerformanceInsights> trackPerformance({
    required List<EvaluationResult> history,
    required Duration timePeriod,
  }) async {
    if (history.isEmpty) {
      return const PerformanceInsights(
        averageScore: 0.0,
        improvementRate: 0.0,
        strongestCategories: [],
        weakestCategories: [],
        recommendation: 'Complete a test to see performance insights.',
      );
    }

    final averageScore =
        (history.where((r) => r.correct).length / history.length) * 100.0;

    double improvementRate = 0.0;
    if (history.length >= 2) {
      final split = history.length ~/ 2;
      final first = history.sublist(0, split);
      final second = history.sublist(split);
      final a = first.where((r) => r.correct).length / first.length * 100.0;
      final b = second.where((r) => r.correct).length / second.length * 100.0;
      if (a > 0) improvementRate = ((b - a) / a) * 100.0;
    }

    final (strongest, weakest) = _topBottomCategories(history);
    final recommendation = _buildRecommendation(
      averageScore: averageScore,
      improvementRate: improvementRate,
      strongest: strongest,
      weakest: weakest,
    );

    return PerformanceInsights(
      averageScore: averageScore,
      improvementRate: improvementRate,
      strongestCategories: strongest,
      weakestCategories: weakest,
      recommendation: recommendation,
    );
  }

  (List<models.Category>, List<models.Category>) _topBottomCategories(
    List<EvaluationResult> history,
  ) {
    final totals = <models.Category, int>{};
    final correct = <models.Category, int>{};
    for (final r in history) {
      final c = r.category;
      if (c == null) continue;
      totals[c] = (totals[c] ?? 0) + 1;
      if (r.correct) correct[c] = (correct[c] ?? 0) + 1;
    }
    if (totals.isEmpty) return (const [], const []);

    final accuracy = {
      for (final c in totals.keys) c: (correct[c] ?? 0) / totals[c]!,
    };
    final sorted = accuracy.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final top = sorted
        .where((e) => e.value >= 0.7)
        .map((e) => e.key)
        .take(2)
        .toList();
    final bottom = sorted.reversed
        .where((e) => e.value < 0.5)
        .map((e) => e.key)
        .take(2)
        .toList();
    return (top, bottom);
  }

  String _buildRecommendation({
    required double averageScore,
    required double improvementRate,
    required List<models.Category> strongest,
    required List<models.Category> weakest,
  }) {
    final buf = StringBuffer();
    if (averageScore >= 80) {
      buf.write('Excellent performance. ');
    } else if (averageScore >= 60) {
      buf.write('Solid performance. ');
    } else {
      buf.write('Keep practicing to improve. ');
    }
    if (improvementRate > 5) {
      buf.write('You are improving steadily. ');
    } else if (improvementRate < -5) {
      buf.write('Recent results have dipped — review fundamentals. ');
    }
    if (weakest.isNotEmpty) {
      buf.write('Focus on ${weakest.map((c) => c.displayName).join(', ')}.');
    } else if (strongest.isNotEmpty) {
      buf.write('Strong in ${strongest.map((c) => c.displayName).join(', ')}.');
    }
    return buf.toString().trim();
  }
}
