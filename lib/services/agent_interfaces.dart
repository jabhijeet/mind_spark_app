import '../models/question.dart';
import '../models/difficulty.dart';
import '../models/category.dart';
import '../models/user_info.dart';
import 'evaluation_service.dart';

/// Base interface shared by all agents.
abstract class Agent {
  String get id;
  String get name;
  String get description;
  bool get isActive;
  Future<void> initialize();
  Future<void> dispose();
}

/// Contract for the single LLM-backed agent: upfront question generation.
abstract class QuestionGeneratorAgent implements Agent {
  Future<List<Question>> generateQuestions({
    required int count,
    required Difficulty difficulty,
    required List<Category> categories,
    UserInfo? userInfo,
    String? performanceHistory,
    void Function(int received, int target)? onProgress,
  });

  List<Category> get supportedCategories;
  List<Difficulty> get supportedDifficulties;
}

/// Local scoring agent. No LLM.
abstract class ScorerAgent implements Agent {
  Future<int?> calculateIQScore({
    required int rawScore,
    required int maxScore,
    required List<EvaluationResult> evaluationResults,
    int? userAge,
  });

  Future<double> calculatePercentile(int iqScore);
  Future<String> getInterpretation(int iqScore);
  Future<String> getDescription(int iqScore);

  Future<PerformanceInsights> trackPerformance({
    required List<EvaluationResult> history,
    required Duration timePeriod,
  });
}

/// LLM-based evaluator agent with fallback to local evaluation.
abstract class EvaluatorAgent implements Agent {
  Future<EvaluationResult> evaluate({
    required Question question,
    required int selectedIndex,
    UserInfo? userInfo,
  });
  
  /// Whether the agent is currently using LLM for evaluation
  bool get isUsingLLM;
  
  /// Fallback to local evaluation when LLM is unavailable
  Future<EvaluationResult> evaluateWithFallback({
    required Question question,
    required int selectedIndex,
    UserInfo? userInfo,
  });
}

class PerformanceInsights {
  final double averageScore;
  final double improvementRate;
  final List<Category> strongestCategories;
  final List<Category> weakestCategories;
  final String recommendation;

  const PerformanceInsights({
    required this.averageScore,
    required this.improvementRate,
    required this.strongestCategories,
    required this.weakestCategories,
    required this.recommendation,
  });

  Map<String, dynamic> toJson() => {
        'averageScore': averageScore,
        'improvementRate': improvementRate,
        'strongestCategories': strongestCategories.map((c) => c.name).toList(),
        'weakestCategories': weakestCategories.map((c) => c.name).toList(),
        'recommendation': recommendation,
      };
}
