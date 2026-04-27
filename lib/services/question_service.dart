import 'package:flutter/foundation.dart' as foundation;
import 'package:mind_spark_app/models/difficulty.dart';
import 'package:mind_spark_app/models/question.dart';
import 'package:mind_spark_app/models/llm_config.dart';
import 'package:mind_spark_app/models/category.dart';
import 'package:mind_spark_app/services/encryption_service.dart';
import 'package:mind_spark_app/services/llm_service.dart';
import 'package:mind_spark_app/services/prompt_service.dart';
import 'package:mind_spark_app/core/exceptions.dart';

/// Fetches the full set of quiz questions from an LLM in a single call.
/// The app is designed so that once questions are loaded, no further LLM
/// interaction is required — evaluation and scoring are fully on-device.
class QuestionService {
  LLMConfig? _llmConfig;
  LLMService? _llmService;

  QuestionService({LLMConfig? llmConfig}) {
    if (llmConfig != null) {
      _llmConfig = llmConfig;
      _llmService = LLMService(
        config: llmConfig,
        encryptionService: EncryptionService.isInitialized
            ? EncryptionService.instance
            : null,
      );
    }
  }

  void updateLLMConfig(LLMConfig config) {
    _llmConfig = config;
    _llmService = LLMService(
      config: config,
      encryptionService: EncryptionService.isInitialized
          ? EncryptionService.instance
          : null,
    );
  }

  /// Fetches [count] questions for the given [difficulty] and [categories].
  /// LLM is the single source of truth — no local fallback.
  Future<List<Question>> fetchQuestions({
    required int count,
    Difficulty difficulty = Difficulty.medium,
    List<Category>? categories,
    Map<String, dynamic>? userParams,
    void Function(int received, int target)? onProgress,
  }) async {
    final service = _llmService;
    final config = _llmConfig;
    if (service == null || config == null || !config.enabled) {
      throw LLMConfigException(
        message: 'LLM is not configured. Configure a provider in Settings.',
        provider: config?.provider.name,
      );
    }

    final cats = categories ?? const [Category.patterns, Category.sequences, Category.analogy, Category.visualSpatial];

    try {
      final questions = await service.generateQuestions(
        count: count,
        categories: cats,
        difficulty: difficulty,
        promptTemplate: PromptService.defaultTemplate,
        userParams: userParams,
        onProgress: onProgress,
      );
      if (questions.isEmpty) {
        throw LLMNoQuestionsException(provider: config.provider.name);
      }
      return questions;
    } catch (e) {
      if (e is LLMException) {
        foundation.debugPrint('LLM generation failed: ${e.runtimeType} - ${e.message}');
        rethrow;
      }
      throw LLMException(
        message: 'Failed to generate questions: $e',
        provider: config.provider.name,
      );
    }
  }
}
