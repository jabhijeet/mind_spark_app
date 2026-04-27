import 'package:flutter/foundation.dart' as foundation;
import '../models/category.dart' as models;
import '../models/difficulty.dart';
import '../models/llm_config.dart';
import '../models/question.dart';
import '../models/user_info.dart';
import 'agent_interfaces.dart' as interfaces;
import 'encryption_service.dart';
import 'evaluation_service.dart';
import 'evaluator_agent.dart';
import 'llm_service.dart';
import 'question_generator_agent.dart';
import 'scorer_agent.dart';

/// Coordinates the three agents in the refactored flow:
/// - QuestionGenerator (LLM, streaming, single upfront call)
/// - Evaluator (LLM with fallback to local evaluation)
/// - Scorer (fully local, no LLM)
class AgentManager {
  late interfaces.QuestionGeneratorAgent _questionGenerator;
  late interfaces.EvaluatorAgent _evaluator;
  late interfaces.ScorerAgent _scorer;

  UserInfo? _userInfo;
  LLMConfig? _llmConfig;
  bool _isInitialized = false;

  Future<void> initialize({LLMConfig? llmConfig, UserInfo? userInfo}) async {
    if (_isInitialized) return;
    _userInfo = userInfo;
    _llmConfig = llmConfig;

    _questionGenerator = QuestionGeneratorAgentImpl(llmConfig: llmConfig);
    await _questionGenerator.initialize();

    // Create LLM service for evaluator if config is provided
    LLMService? llmServiceForEvaluator;
    if (llmConfig != null && llmConfig.apiKey.isNotEmpty) {
      llmServiceForEvaluator = LLMService(
        config: llmConfig,
        encryptionService: EncryptionService.isInitialized
            ? EncryptionService.instance
            : null,
      );
    }
    
    _evaluator = EvaluatorAgentImpl(llmService: llmServiceForEvaluator);
    await _evaluator.initialize();

    _scorer = ScorerAgentImpl();
    await _scorer.initialize();

    _isInitialized = true;
  }

  Future<void> dispose() async {
    if (!_isInitialized) return;
    await _questionGenerator.dispose();
    await _scorer.dispose();
    _isInitialized = false;
  }

  Future<List<Question>> generateQuestions({
    required int count,
    required Difficulty difficulty,
    required List<models.Category> categories,
    void Function(int received, int target)? onProgress,
  }) async {
    _checkInitialized();
    foundation.debugPrint(
      'Generating $count questions difficulty=$difficulty categories=$categories',
    );
    return _questionGenerator.generateQuestions(
      count: count,
      difficulty: difficulty,
      categories: categories,
      userInfo: _userInfo,
      onProgress: onProgress,
    );
  }

  /// Get recommended categories based on user information
  Future<List<models.Category>> recommendCategories({
    int maxRetries = 2,
    Duration retryDelay = const Duration(seconds: 1),
  }) async {
    _checkInitialized();
    
    // If no LLM config is available, return all categories as fallback
    if (_llmConfig == null || _llmConfig!.apiKey.isEmpty) {
      foundation.debugPrint('No LLM config available, using all categories as fallback');
      return models.Category.values;
    }
    
    try {
      // Create LLM service instance
      final llmService = LLMService(
        config: _llmConfig!,
        encryptionService: EncryptionService.isInitialized
            ? EncryptionService.instance
            : null,
      );
      
      // Prepare user parameters from user info
      final userParams = _userInfo?.toMap() ?? {};
      
      foundation.debugPrint('Requesting category recommendations for user: $_userInfo');
      
      // Call LLM service to get recommended categories
      final recommendedCategories = await llmService.recommendCategories(
        userParams: userParams,
        maxRetries: maxRetries,
        retryDelay: retryDelay,
      );
      
      foundation.debugPrint('Recommended categories: $recommendedCategories');
      
      // Ensure we have at least one category
      if (recommendedCategories.isEmpty) {
        foundation.debugPrint('No categories recommended, using all categories as fallback');
        return models.Category.values;
      }
      
      return recommendedCategories;
    } catch (e) {
      foundation.debugPrint('Error getting category recommendations: $e');
      // Fallback to all categories
      return models.Category.values;
    }
  }

  /// Evaluate a single answer using the evaluator agent (LLM with fallback)
  Future<EvaluationResult> evaluateAnswer({
    required Question question,
    required int selectedIndex,
  }) async {
    _checkInitialized();
    return _evaluator.evaluate(
      question: question,
      selectedIndex: selectedIndex,
      userInfo: _userInfo,
    );
  }

  /// Evaluate a single answer with explicit fallback mode
  Future<EvaluationResult> evaluateAnswerWithFallback({
    required Question question,
    required int selectedIndex,
  }) async {
    _checkInitialized();
    return _evaluator.evaluateWithFallback(
      question: question,
      selectedIndex: selectedIndex,
      userInfo: _userInfo,
    );
  }

  Future<int?> calculateIQScore({
    required int rawScore,
    required int maxScore,
    required List<EvaluationResult> evaluationResults,
  }) async {
    _checkInitialized();
    return _scorer.calculateIQScore(
      rawScore: rawScore,
      maxScore: maxScore,
      evaluationResults: evaluationResults,
      userAge: _userInfo?.age,
    );
  }

  Future<double> calculatePercentile(int iqScore) {
    _checkInitialized();
    return _scorer.calculatePercentile(iqScore);
  }

  Future<String> getInterpretation(int iqScore) {
    _checkInitialized();
    return _scorer.getInterpretation(iqScore);
  }

  Future<String> getDescription(int iqScore) {
    _checkInitialized();
    return _scorer.getDescription(iqScore);
  }

  Future<interfaces.PerformanceInsights> trackPerformance({
    required List<EvaluationResult> history,
    required Duration timePeriod,
  }) {
    _checkInitialized();
    return _scorer.trackPerformance(history: history, timePeriod: timePeriod);
  }

  /// Run a complete three-agent workflow:
  /// 1. Generate questions using QuestionGeneratorAgent
  /// 2. Evaluate answers using EvaluatorAgent (with fallback)
  /// 3. Calculate IQ score using ScorerAgent
  Future<ThreeAgentWorkflowResult> runCompleteWorkflow({
    required int questionCount,
    required Difficulty difficulty,
    required List<models.Category> categories,
    required List<int> selectedAnswers, // Must match generated questions count
    UserInfo? userInfo,
    void Function(int received, int target)? onProgress,
  }) async {
    _checkInitialized();
    
    // Step 1: Generate questions
    foundation.debugPrint('Three-agent workflow: Generating $questionCount questions');
    final questions = await generateQuestions(
      count: questionCount,
      difficulty: difficulty,
      categories: categories,
      onProgress: onProgress,
    );
    
    // Step 2: Evaluate answers
    foundation.debugPrint('Three-agent workflow: Evaluating ${selectedAnswers.length} answers');
    final evaluationResults = <EvaluationResult>[];
    for (int i = 0; i < questions.length && i < selectedAnswers.length; i++) {
      final result = await evaluateAnswer(
        question: questions[i],
        selectedIndex: selectedAnswers[i],
      );
      evaluationResults.add(result);
    }
    
    // Step 3: Calculate score
    foundation.debugPrint('Three-agent workflow: Calculating IQ score');
    final rawScore = evaluationResults.where((r) => r.correct).length;
    final iqScore = await calculateIQScore(
      rawScore: rawScore,
      maxScore: questions.length,
      evaluationResults: evaluationResults,
    );
    
    return ThreeAgentWorkflowResult(
      questions: questions,
      evaluationResults: evaluationResults,
      rawScore: rawScore,
      iqScore: iqScore,
      evaluatorUsedLLM: _evaluator.isUsingLLM,
    );
  }

  /// Check health of all agents
  Future<Map<String, bool>> checkAgentHealth() async {
    final health = <String, bool>{};
    
    try {
      health['questionGenerator'] = _questionGenerator.isActive;
    } catch (e) {
      health['questionGenerator'] = false;
    }
    
    try {
      health['evaluator'] = _evaluator.isActive;
    } catch (e) {
      health['evaluator'] = false;
    }
    
    try {
      health['scorer'] = _scorer.isActive;
    } catch (e) {
      health['scorer'] = false;
    }
    
    return health;
  }

  /// Get status of all agents
  Map<String, String> getAgentStatus() {
    return {
      'questionGenerator': '${_questionGenerator.name} (${_questionGenerator.isActive ? 'Active' : 'Inactive'})',
      'evaluator': '${_evaluator.name} (${_evaluator.isActive ? 'Active' : 'Inactive'}${_evaluator.isUsingLLM ? ', Using LLM' : ', Using Local'})',
      'scorer': '${_scorer.name} (${_scorer.isActive ? 'Active' : 'Inactive'})',
    };
  }

  interfaces.QuestionGeneratorAgent get questionGenerator => _questionGenerator;
  interfaces.EvaluatorAgent get evaluator => _evaluator;
  interfaces.ScorerAgent get scorer => _scorer;

  void _checkInitialized() {
    if (!_isInitialized) {
      throw StateError('AgentManager must be initialized before use.');
    }
  }

  static Future<AgentManager> createAndInitialize({
    LLMConfig? llmConfig,
    UserInfo? userInfo,
  }) async {
    final m = AgentManager();
    await m.initialize(llmConfig: llmConfig, userInfo: userInfo);
    return m;
  }
}

/// Result of a complete three-agent workflow
class ThreeAgentWorkflowResult {
  final List<Question> questions;
  final List<EvaluationResult> evaluationResults;
  final int rawScore;
  final int? iqScore;
  final bool evaluatorUsedLLM;

  const ThreeAgentWorkflowResult({
    required this.questions,
    required this.evaluationResults,
    required this.rawScore,
    required this.iqScore,
    required this.evaluatorUsedLLM,
  });

  Map<String, dynamic> toJson() => {
    'questions': questions.map((q) => q.toJson()).toList(),
    'evaluationResults': evaluationResults.map((r) => r.toJson()).toList(),
    'rawScore': rawScore,
    'iqScore': iqScore,
    'evaluatorUsedLLM': evaluatorUsedLLM,
    'correctCount': evaluationResults.where((r) => r.correct).length,
    'totalQuestions': questions.length,
  };
}
