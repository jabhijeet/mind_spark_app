import 'dart:math' as math;
import 'package:mind_spark_app/services/irt_scoring_service.dart';
import 'package:mind_spark_app/models/user_info.dart';

/// IQ conversion utilities. Norm-centered at 100, SD=15.
///
/// Scoring model:
///
/// * Primary: IRT Rasch when there are enough responses and at least two
///   difficulty levels. Ability θ maps linearly to IQ.
/// * Secondary: item-weighted z-scoring. Each item has an expected correct
///   probability at θ=0 derived from its difficulty (easy≈0.73, medium=0.5,
///   hard≈0.27). The expected total and its variance define a proper mean
///   and SD for the raw score, which is then z-scored to the IQ scale.
///
/// We explicitly do NOT use the "raw score ~ 50% ± 15% of items" heuristic
/// because it is not defensible as a norm.
class IQCalculator {
  static const double iqMean = 100.0;
  static const double iqStdDev = 15.0;
  static const double _minIq = 40.0;
  static const double _maxIq = 160.0;

  /// Difficulty -> Rasch b-parameter. Must stay in sync with
  /// [IRTScoringService].
  static const Map<String, double> _bByDifficulty = {
    'easy': -1.0,
    'medium': 0.0,
    'hard': 1.0,
  };

  static double _expectedPAtZero(String difficulty) {
    final b = _bByDifficulty[difficulty.toLowerCase()] ?? 0.0;
    // P(correct | theta=0) for 4 options using 3PL with c=0.25
    final raschP = 1.0 / (1.0 + math.exp(b));
    return 0.25 + 0.75 * raschP;
  }

  /// Principled CTT fallback: given a list of (difficulty, correct) responses,
  /// compute IQ as a z-score of the raw total under the Rasch null model
  /// (θ=0) with variance summed across items.
  static int calculateIQWeighted(List<({String difficulty, bool correct})> items, {UserInfo? userInfo}) {
    if (items.isEmpty) return iqMean.toInt();

    double expected = 0.0;
    double variance = 0.0;
    int actual = 0;
    for (final it in items) {
      final p = _expectedPAtZero(it.difficulty);
      expected += p;
      variance += p * (1.0 - p);
      if (it.correct) actual++;
    }

    if (actual == 0) return _minIq.toInt();

    if (variance <= 0) return iqMean.toInt();
    final sd = math.sqrt(variance);
    // Increased penalty if they perform mathematically worse than random guessing
    double z = (actual - expected) / sd;
    if (actual <= items.length * 0.25) {
      z -= 1.0; // additional handicap for failing to beat chance
    }
    final baseIq = _toIq(iqMean + iqStdDev * z);
    return _applyDemographicNorms(baseIq, userInfo);
  }

  /// Back-compat wrapper around [calculateIQWeighted] for call-sites that
  /// only have a raw score and total, treating every item as medium.
  static int calculateIQ({
    required int rawScore,
    required int maxScore,
  }) {
    if (maxScore <= 0) return iqMean.toInt();
    final items = List<({String difficulty, bool correct})>.generate(
      maxScore,
      (i) => (difficulty: 'medium', correct: i < rawScore),
    );
    return calculateIQWeighted(items);
  }

  /// Convenience: z-score from raw-percent under the medium-only null model.
  /// Prefer [calculateIQWeighted] when per-item difficulty is available.
  static int calculateIQFromPercentage({
    required double percentage,
    int itemCount = 20,
  }) {
    if (itemCount <= 0) return iqMean.toInt();
    final rawScore = ((percentage / 100.0) * itemCount).round().clamp(0, itemCount);
    return calculateIQ(rawScore: rawScore, maxScore: itemCount);
  }

  static String interpretIQ(int iqScore) {
    if (iqScore >= 130) return 'Very Superior';
    if (iqScore >= 120) return 'Superior';
    if (iqScore >= 110) return 'High Average';
    if (iqScore >= 90) return 'Average';
    if (iqScore >= 80) return 'Low Average';
    if (iqScore >= 70) return 'Borderline';
    return 'Extremely Low';
  }

  static String getIQDescription(int iqScore) {
    if (iqScore >= 130) {
      return 'Exceptional cognitive performance — top 2% of the reference distribution.';
    }
    if (iqScore >= 120) {
      return 'Well above average — top 9% of the reference distribution.';
    }
    if (iqScore >= 110) {
      return 'Above average — top 25% of the reference distribution.';
    }
    if (iqScore >= 90) {
      return 'Within the average range.';
    }
    if (iqScore >= 80) {
      return 'Below average — bottom 25% of the reference distribution.';
    }
    if (iqScore >= 70) {
      return 'Borderline — bottom 9% of the reference distribution.';
    }
    return 'Well below the reference distribution.';
  }

  static double calculatePercentile(int iqScore) {
    final z = (iqScore - iqMean) / iqStdDev;
    final cdf = 0.5 * (1.0 + _erf(z / math.sqrt(2.0)));
    return (cdf * 100.0).clamp(0.0, 100.0);
  }

  static double _erf(double x) {
    const a1 = 0.254829592;
    const a2 = -0.284496736;
    const a3 = 1.421413741;
    const a4 = -1.453152027;
    const a5 = 1.061405429;
    const p = 0.3275911;
    final sign = x < 0 ? -1 : 1;
    final ax = x.abs();
    final t = 1.0 / (1.0 + p * ax);
    final y = 1.0 -
        (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) *
            t *
            math.exp(-ax * ax);
    return sign * y;
  }

  /// IRT-based IQ (Rasch ability → IQ scale).
  static int calculateIQIRT(List<IRTResponse> responses, {UserInfo? userInfo}) {
    if (responses.isEmpty) return iqMean.toInt();
    final correct = responses.where((r) => r.correct).length;
    if (correct == 0) return _minIq.toInt();

    final theta = IRTScoringService.estimateAbility(responses);
    final baseIq = IRTScoringService.convertToIQ(theta);
    return _applyDemographicNorms(baseIq, userInfo);
  }

  /// Full IRT report with confidence interval and category breakdown.
  static Map<String, dynamic> calculateIRTReport(List<IRTResponse> responses, {UserInfo? userInfo}) {
    if (responses.isEmpty) {
      return {
        'irt_iq': iqMean.toInt(),
        'theta': 0.0,
        'standard_error': 1.0,
        'confidence_interval': {'lower': 0.0, 'upper': 0.0, 'level': 0.95},
        'category_performance': {},
        'difficulty_calibration': {},
        'interpretation': 'Insufficient data',
      };
    }

    final correct = responses.where((r) => r.correct).length;
    if (correct == 0) {
      return {
        'irt_iq': _minIq.toInt(),
        'traditional_iq': _minIq.toInt(),
        'theta': -3.0,
        'standard_error': 1.0,
        'confidence_interval': {
          'lower': _minIq.toInt(),
          'upper': _minIq.toInt(),
          'level': 0.95,
        },
        'raw_score': '0/${responses.length}',
        'accuracy': 0.0,
        'category_performance': {},
        'difficulty_calibration': {},
        'interpretation': interpretIQ(_minIq.toInt()),
        'description': getIQDescription(_minIq.toInt()),
        'percentile': calculatePercentile(_minIq.toInt()),
      };
    }

    final theta = IRTScoringService.estimateAbility(responses);
    final baseIrtIq = IRTScoringService.convertToIQ(theta);
    final irtIq = _applyDemographicNorms(baseIrtIq, userInfo);
    final se = IRTScoringService.standardError(responses, theta);
    final (lower, upper) = IRTScoringService.confidenceInterval(theta, se);

    final accuracy = (correct / responses.length) * 100;
    final traditionalIq = calculateIQWeighted(
      responses
          .map((r) => (difficulty: r.difficulty, correct: r.correct))
          .toList(),
      userInfo: userInfo,
    );

    return {
      'irt_iq': irtIq,
      'traditional_iq': traditionalIq,
      'theta': theta,
      'standard_error': se,
      'confidence_interval': {
        'lower': IRTScoringService.convertToIQ(lower),
        'upper': IRTScoringService.convertToIQ(upper),
        'level': 0.95,
      },
      'raw_score': '$correct/${responses.length}',
      'accuracy': accuracy,
      'category_performance': IRTScoringService.analyzeCategoryPerformance(responses),
      'difficulty_calibration': IRTScoringService.difficultyCalibrationReport(responses),
      'interpretation': interpretIQ(irtIq),
      'description': getIQDescription(irtIq),
      'percentile': calculatePercentile(irtIq),
    };
  }

  static int _toIq(double v) => v.clamp(_minIq, _maxIq).round();

  /// Applies a simplified age-based norming curve representing standard fluid intelligence
  /// maturation and decline. Note: Gender and Location do NOT adjust the raw mathematical score
  /// to maintain scientific fairness, but they are used in the prompt to ensure contextual neutrality.
  static int _applyDemographicNorms(int baseIq, UserInfo? userInfo) {
    if (userInfo == null || userInfo.age == null) return baseIq;
    
    final age = userInfo.age!;
    double adjustment = 0.0;
    
    // Fluid intelligence peaks around age 20-25. Form a simple mock adjustment curve.
    if (age < 16) {
      // Younger participants get a boost since it's harder for them relative to adults.
      adjustment = (16 - age) * 1.5;
    } else if (age > 45) {
      // Older participants get a slight boost for cognitive decline over time.
      adjustment = (age - 45) * 0.2;
    }
    
    return _toIq(baseIq + adjustment);
  }
}
