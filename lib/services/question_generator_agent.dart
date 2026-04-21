import 'package:flutter/foundation.dart' as foundation;
import 'package:mind_spark_app/models/category.dart';
import 'package:mind_spark_app/models/difficulty.dart';
import 'package:mind_spark_app/models/question.dart';
import 'package:mind_spark_app/models/llm_config.dart';
import 'package:mind_spark_app/services/agent_interfaces.dart';
import 'package:mind_spark_app/services/question_service.dart';
import 'package:mind_spark_app/services/llm_config_service.dart';
import 'package:mind_spark_app/models/user_info.dart';

class QuestionGeneratorAgentImpl implements QuestionGeneratorAgent {
  static const String _id = 'question_generator_agent';
  static const String _name = 'Question Generator Agent';
  static const String _description =
      'Generates the full quiz via a single LLM call with streaming progress';

  final QuestionService _questionService;
  LLMConfig? _llmConfig;
  bool _isActive = false;

  QuestionGeneratorAgentImpl({LLMConfig? llmConfig})
      : _questionService = QuestionService(llmConfig: llmConfig) {
    _llmConfig = llmConfig;
  }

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
    if (_llmConfig == null) {
      _llmConfig = await LLMConfigService.loadConfig();
      if (_llmConfig != null) _questionService.updateLLMConfig(_llmConfig!);
    }
    _isActive = true;
  }

  @override
  Future<void> dispose() async {
    _isActive = false;
  }

  @override
  Future<List<Question>> generateQuestions({
    required int count,
    required Difficulty difficulty,
    required List<Category> categories,
    UserInfo? userInfo,
    String? performanceHistory,
    void Function(int received, int target)? onProgress,
  }) async {
    if (!_isActive) await initialize();

    final userParams = <String, dynamic>{};
    if (userInfo?.age != null) userParams['age'] = userInfo!.age;
    if (userInfo?.gender != null) userParams['gender'] = userInfo!.gender;
    if (userInfo?.country != null) userParams['country'] = userInfo!.country;
    if (performanceHistory != null) userParams['performanceHistory'] = performanceHistory;

    try {
      return await _questionService.fetchQuestions(
        count: count,
        difficulty: difficulty,
        categories: categories,
        userParams: userParams.isEmpty ? null : userParams,
        onProgress: onProgress,
      );
    } catch (e) {
      foundation.debugPrint('QuestionGeneratorAgent: $e');
      rethrow;
    }
  }

  @override
  List<Category> get supportedCategories => Category.values;
  @override
  List<Difficulty> get supportedDifficulties => Difficulty.values;

  void updateLLMConfig(LLMConfig config) {
    _llmConfig = config;
    _questionService.updateLLMConfig(config);
  }
}
