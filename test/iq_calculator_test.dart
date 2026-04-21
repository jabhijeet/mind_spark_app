import 'package:flutter_test/flutter_test.dart';
import 'package:mind_spark_app/services/iq_calculator.dart';
import 'package:mind_spark_app/services/irt_scoring_service.dart';

void main() {
  group('IQCalculator - classical (all-medium) IQ', () {
    test('returns 100 for exactly average performance (50% of medium items)', () {
      // Medium p=0.5 so expected = 5/10; raw=5 => z=0 => IQ=100.
      expect(IQCalculator.calculateIQ(rawScore: 5, maxScore: 10), 100);
    });

    test('returns > 100 for above-average performance', () {
      // Medium expected=5, var=2.5, sd≈1.581
      // raw=8 => z≈1.897 => IQ≈128
      final iq = IQCalculator.calculateIQ(rawScore: 8, maxScore: 10);
      expect(iq, greaterThan(100));
      expect(iq, inInclusiveRange(125, 132));
    });

    test('returns < 100 for below-average performance', () {
      // raw=2 => z≈-1.897 => IQ≈72
      final iq = IQCalculator.calculateIQ(rawScore: 2, maxScore: 10);
      expect(iq, lessThan(100));
      expect(iq, inInclusiveRange(68, 75));
    });

    test('clamps to [40, 160]', () {
      final high = IQCalculator.calculateIQ(rawScore: 100, maxScore: 100);
      expect(high, inInclusiveRange(40, 160));

      final low = IQCalculator.calculateIQ(rawScore: 0, maxScore: 100);
      expect(low, inInclusiveRange(40, 160));
    });

    test('handles maxScore=0 gracefully', () {
      expect(IQCalculator.calculateIQ(rawScore: 0, maxScore: 0), 100);
    });
  });

  group('IQCalculator - item-weighted IQ', () {
    test('mixed-difficulty perfect run is above average', () {
      final items = <({String difficulty, bool correct})>[
        (difficulty: 'easy', correct: true),
        (difficulty: 'medium', correct: true),
        (difficulty: 'hard', correct: true),
      ];
      final iq = IQCalculator.calculateIQWeighted(items);
      expect(iq, greaterThan(100));
    });

    test('matching raw count yields the same CTT IQ regardless of which item', () {
      // Item-weighted CTT scores the raw total against the Rasch-null
      // expected total and variance — it does not differentiate which
      // specific item was answered. (Use IRT for that differentiation.)
      final easyOnly = IQCalculator.calculateIQWeighted([
        (difficulty: 'easy', correct: true),
        (difficulty: 'medium', correct: false),
        (difficulty: 'hard', correct: false),
      ]);
      final hardOnly = IQCalculator.calculateIQWeighted([
        (difficulty: 'easy', correct: false),
        (difficulty: 'medium', correct: false),
        (difficulty: 'hard', correct: true),
      ]);
      expect(hardOnly, easyOnly);
    });

    test('empty responses return mean IQ', () {
      expect(IQCalculator.calculateIQWeighted(const []), 100);
    });
  });

  group('IQCalculator - IRT', () {
    test('IRT IQ for mixed correct-on-hard, wrong-on-easy favours ability', () {
      final responses = [
        IRTResponse(difficulty: 'hard', correct: true),
        IRTResponse(difficulty: 'hard', correct: true),
        IRTResponse(difficulty: 'medium', correct: true),
        IRTResponse(difficulty: 'easy', correct: true),
      ];
      final iq = IQCalculator.calculateIQIRT(responses);
      expect(iq, greaterThan(100));
    });

    test('IRT IQ for all-wrong is the floor', () {
      final responses = [
        IRTResponse(difficulty: 'easy', correct: false),
        IRTResponse(difficulty: 'medium', correct: false),
        IRTResponse(difficulty: 'hard', correct: false),
      ];
      final iq = IQCalculator.calculateIQIRT(responses);
      expect(iq, lessThan(100));
    });

    test('empty IRT responses return mean IQ', () {
      expect(IQCalculator.calculateIQIRT(const []), 100);
    });

    test('IRT differentiates when item sets differ in difficulty', () {
      // 3/4 correct on a hard-weighted set implies higher θ than 3/4
      // correct on an easy-weighted set.
      final hardSet = IQCalculator.calculateIQIRT([
        IRTResponse(difficulty: 'hard', correct: true),
        IRTResponse(difficulty: 'hard', correct: true),
        IRTResponse(difficulty: 'hard', correct: true),
        IRTResponse(difficulty: 'hard', correct: false),
      ]);
      final easySet = IQCalculator.calculateIQIRT([
        IRTResponse(difficulty: 'easy', correct: true),
        IRTResponse(difficulty: 'easy', correct: true),
        IRTResponse(difficulty: 'easy', correct: true),
        IRTResponse(difficulty: 'easy', correct: false),
      ]);
      expect(hardSet, greaterThan(easySet));
    });
  });

  group('IQCalculator - interpretation and percentile', () {
    test('interpretIQ returns correct classification', () {
      expect(IQCalculator.interpretIQ(135), 'Very Superior');
      expect(IQCalculator.interpretIQ(125), 'Superior');
      expect(IQCalculator.interpretIQ(115), 'High Average');
      expect(IQCalculator.interpretIQ(100), 'Average');
      expect(IQCalculator.interpretIQ(85), 'Low Average');
      expect(IQCalculator.interpretIQ(75), 'Borderline');
      expect(IQCalculator.interpretIQ(65), 'Extremely Low');
    });

    test('getIQDescription returns non-empty string', () {
      expect(IQCalculator.getIQDescription(100), isNotEmpty);
      expect(IQCalculator.getIQDescription(130), isNotEmpty);
      expect(IQCalculator.getIQDescription(70), isNotEmpty);
    });

    test('calculatePercentile returns expected values', () {
      expect(IQCalculator.calculatePercentile(100), closeTo(50.0, 1.0));
      expect(IQCalculator.calculatePercentile(130), greaterThan(97.0));
      expect(IQCalculator.calculatePercentile(70), lessThan(3.0));
    });
  });

  group('IQCalculator - calculateIQFromPercentage', () {
    test('50% of 20 items returns 100', () {
      expect(
        IQCalculator.calculateIQFromPercentage(percentage: 50, itemCount: 20),
        100,
      );
    });

    test('100% is clamped below 160', () {
      final iq = IQCalculator.calculateIQFromPercentage(percentage: 100);
      expect(iq, inInclusiveRange(40, 160));
    });
  });
}
