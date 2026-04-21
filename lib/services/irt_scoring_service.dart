import 'dart:math' as math;

/// Rasch (1-PL) IRT scoring aligned with the app's 3-level Difficulty enum.
class IRTScoringService {
  /// b-parameters tuned to the 3-level enum (easy / medium / hard).
  static const Map<String, double> _difficultyMap = {
    'easy': -1.0,
    'medium': 0.0,
    'hard': 1.0,
  };
  static const double _defaultDifficulty = 0.0;
  static const int _maxIterations = 50;
  static const double _convergenceThreshold = 0.001;

  /// MLE of ability (θ) via Newton–Raphson.
  static double estimateAbility(List<IRTResponse> responses) {
    if (responses.isEmpty) return 0.0;

    double theta = 0.0;
    double prev;
    int iter = 0;
    do {
      prev = theta;
      double grad = 0.0;
      double hess = 0.0;
      for (final r in responses) {
        final b = _b(r.difficulty);
        final p = _p(theta, b);
        grad += (r.correct ? 1.0 : 0.0) - p;
        hess += -p * (1.0 - p);
      }
      if (hess.abs() > 1e-10) theta = theta - grad / hess;
      iter++;
    } while ((theta - prev).abs() > _convergenceThreshold && iter < _maxIterations);

    return theta.clamp(-3.0, 3.0);
  }

  /// Maps θ to the IQ scale (mean=100, SD=15).
  static int convertToIQ(double theta) =>
      (100.0 + theta * 15.0).clamp(40.0, 160.0).round();

  static double probabilityCorrect(double theta, String difficulty) =>
      _p(theta, _b(difficulty));

  static double _p(double theta, double b) => 1.0 / (1.0 + math.exp(-(theta - b)));

  static double _b(String difficulty) =>
      _difficultyMap[difficulty.toLowerCase()] ?? _defaultDifficulty;

  /// Standard error of θ (inverse of information).
  static double standardError(List<IRTResponse> responses, double theta) {
    if (responses.isEmpty) return 1.0;
    double info = 0.0;
    for (final r in responses) {
      final p = _p(theta, _b(r.difficulty));
      info += p * (1.0 - p);
    }
    return info > 0 ? 1.0 / math.sqrt(info) : 1.0;
  }

  /// Returns CI bounds in θ-space.
  static (double, double) confidenceInterval(
    double theta,
    double se, {
    double confidenceLevel = 0.95,
  }) {
    final z = _zForConfidence(confidenceLevel);
    final m = z * se;
    return (theta - m, theta + m);
  }

  static double _zForConfidence(double level) {
    if (level >= 0.99) return 2.576;
    if (level >= 0.95) return 1.960;
    if (level >= 0.90) return 1.645;
    return 1.960;
  }

  /// Per-category average expected-correct probability (0–100).
  /// Estimates θ once per category instead of per response.
  static Map<String, double> analyzeCategoryPerformance(
    List<IRTResponse> responses,
  ) {
    final byCategory = <String, List<IRTResponse>>{};
    for (final r in responses) {
      final c = r.category;
      if (c == null) continue;
      byCategory.putIfAbsent(c, () => []).add(r);
    }

    final out = <String, double>{};
    for (final entry in byCategory.entries) {
      final list = entry.value;
      if (list.isEmpty) continue;
      final theta = estimateAbility(list);
      double sum = 0.0;
      for (final r in list) {
        sum += _p(theta, _b(r.difficulty));
      }
      out[entry.key] = (sum / list.length) * 100.0;
    }
    return out;
  }

  /// Empirical p-values per difficulty vs. expected p-value at θ=0.
  static Map<String, dynamic> difficultyCalibrationReport(
    List<IRTResponse> responses,
  ) {
    final byDifficulty = <String, List<bool>>{};
    for (final r in responses) {
      byDifficulty.putIfAbsent(r.difficulty, () => []).add(r.correct);
    }

    final report = <String, dynamic>{};
    for (final e in byDifficulty.entries) {
      final total = e.value.length;
      final correct = e.value.where((c) => c).length;
      report[e.key] = {
        'total': total,
        'correct': correct,
        'p_value': total > 0 ? correct / total : 0.0,
        'expected_p': _p(0.0, _b(e.key)),
      };
    }
    return report;
  }
}

class IRTResponse {
  final String difficulty;
  final bool correct;
  final String? category;
  final double? responseTime;

  const IRTResponse({
    required this.difficulty,
    required this.correct,
    this.category,
    this.responseTime,
  });
}
