import 'package:flutter/foundation.dart';

enum LLMProvider {
  ollama,
  huggingFace,
  openRouter,
  openAI,
  anthropic,
  gemini,
  custom,
}

extension LLMProviderExtension on LLMProvider {
  String get displayName {
    switch (this) {
      case LLMProvider.ollama:
        return 'Ollama';
      case LLMProvider.huggingFace:
        return 'Hugging Face';
      case LLMProvider.openRouter:
        return 'OpenRouter';
      case LLMProvider.openAI:
        return 'OpenAI';
      case LLMProvider.anthropic:
        return 'Anthropic';
      case LLMProvider.gemini:
        return 'Google Gemini';
      case LLMProvider.custom:
        return 'Custom API';
    }
  }

  String get baseUrl {
    switch (this) {
      case LLMProvider.ollama:
        return 'http://localhost:11434';
      case LLMProvider.huggingFace:
        return 'https://api-inference.huggingface.co';
      case LLMProvider.openRouter:
        return 'https://openrouter.ai/api/v1';
      case LLMProvider.openAI:
        return 'https://api.openai.com/v1';
      case LLMProvider.anthropic:
        return 'https://api.anthropic.com/v1';
      case LLMProvider.gemini:
        return 'https://generativelanguage.googleapis.com/v1';
      case LLMProvider.custom:
        return '';
    }
  }

  String get defaultModel {
    switch (this) {
      case LLMProvider.ollama:
        return 'llama2';
      case LLMProvider.huggingFace:
        return 'gpt2';
      case LLMProvider.openRouter:
        return 'openrouter/free';
      case LLMProvider.openAI:
        return 'gpt-3.5-turbo';
      case LLMProvider.anthropic:
        return 'claude-3-haiku-20240307';
      case LLMProvider.gemini:
        return 'gemini-flash-latest';
      case LLMProvider.custom:
        return '';
    }
  }

  String get description {
    switch (this) {
      case LLMProvider.ollama:
        return 'Run models locally on your machine. Free, private, and offline.';
      case LLMProvider.huggingFace:
        return 'Open-source models via Hugging Face Inference API. Requires API key.';
      case LLMProvider.openRouter:
        return 'Aggregator for many models (OpenAI, Anthropic, etc.). Free tier available.';
      case LLMProvider.openAI:
        return 'Industry-leading models like GPT-3.5 and GPT-4. Paid API.';
      case LLMProvider.anthropic:
        return 'Claude models by Anthropic. Known for safety and long context.';
      case LLMProvider.gemini:
        return 'Google\'s latest Gemini models. Fast and capable.';
      case LLMProvider.custom:
        return 'Use your own API endpoint with any compatible model.';
    }
  }
}

@immutable
class LLMConfig {
  final LLMProvider provider;
  final String apiKey;
  final String baseUrl;
  final String model;
  final Map<String, dynamic>? additionalParams;
  final bool enabled;

  const LLMConfig({
    required this.provider,
    this.apiKey = '',
    this.baseUrl = '',
    this.model = '',
    this.additionalParams,
    this.enabled = true,
  });

  LLMConfig copyWith({
    LLMProvider? provider,
    String? apiKey,
    String? baseUrl,
    String? model,
    Map<String, dynamic>? additionalParams,
    bool? enabled,
  }) {
    return LLMConfig(
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      baseUrl: baseUrl ?? this.baseUrl,
      model: model ?? this.model,
      additionalParams: additionalParams ?? this.additionalParams,
      enabled: enabled ?? this.enabled,
    );
  }

  String get effectiveBaseUrl =>
      baseUrl.isNotEmpty ? baseUrl : provider.baseUrl;

  String get effectiveModel => model.isNotEmpty ? model : provider.defaultModel;

  Map<String, dynamic> toJson() => {
        'provider': provider.index,
        'apiKey': apiKey,
        'baseUrl': baseUrl,
        'model': model,
        'additionalParams': additionalParams,
        'enabled': enabled,
      };

  factory LLMConfig.fromJson(Map<String, dynamic> json) {
    return LLMConfig(
      provider: LLMProvider.values[json['provider'] as int],
      apiKey: json['apiKey'] as String? ?? '',
      baseUrl: json['baseUrl'] as String? ?? '',
      model: json['model'] as String? ?? '',
      additionalParams: json['additionalParams'] as Map<String, dynamic>?,
      enabled: json['enabled'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LLMConfig &&
          runtimeType == other.runtimeType &&
          provider == other.provider &&
          apiKey == other.apiKey &&
          baseUrl == other.baseUrl &&
          model == other.model &&
          mapEquals(additionalParams, other.additionalParams) &&
          enabled == other.enabled;

  @override
  int get hashCode =>
      provider.hashCode ^
      apiKey.hashCode ^
      baseUrl.hashCode ^
      model.hashCode ^
      (additionalParams?.hashCode ?? 0) ^
      enabled.hashCode;
}

