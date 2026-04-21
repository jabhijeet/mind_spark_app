import 'package:mind_spark_app/models/category.dart';
import 'package:mind_spark_app/models/difficulty.dart';
import 'package:mind_spark_app/models/question.dart';

/// Outcome of evaluating a single answer. Evaluation is fully local — we
/// trust the correctIndex returned by the LLM at generation time.
class EvaluationResult {
  final bool correct;
  final String reason;

  /// Difficulty of the question that was answered (not a recommendation
  /// for the next question). Scoring services consume this value.
  final Difficulty questionDifficulty;
  final Category? category;
  final double confidence;

  const EvaluationResult({
    required this.correct,
    required this.reason,
    required this.questionDifficulty,
    this.category,
    this.confidence = 1.0,
  });

  Map<String, dynamic> toJson() => {
        'correct': correct,
        'reason': reason,
        'question_difficulty': questionDifficulty.name,
        'category': category?.name,
        'confidence': confidence,
      };
}

/// Pure-local evaluator. Compares the selected index with the stored
/// correctIndex and records which question was answered so downstream
/// scoring has access to the actual item difficulty and category.
class EvaluationService {
  const EvaluationService();

  EvaluationResult evaluate({
    required Question question,
    required int selectedIndex,
  }) {
    final hasValidKey =
        question.correctIndex >= 0 && question.correctIndex < question.options.length;
    final answered = selectedIndex >= 0 && selectedIndex < question.options.length;
    final correct = hasValidKey && answered && selectedIndex == question.correctIndex;

    return EvaluationResult(
      correct: correct,
      reason: !answered
          ? 'No answer provided.'
          : correct
              ? 'Matches the correct option.'
              : 'Does not match the correct option.',
      questionDifficulty: question.difficulty,
      category: question.category,
    );
  }
}
