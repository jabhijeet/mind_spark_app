// Custom exceptions for the Mind Spark app.

/// Base exception for LLM-related errors.
class LLMException implements Exception {
  final String message;
  final int? statusCode;
  final String? responseBody;
  final String? provider;

  LLMException({
    required this.message,
    this.statusCode,
    this.responseBody,
    this.provider,
  });

  @override
  String toString() {
    final buffer = StringBuffer('LLMException: $message');
    if (statusCode != null) {
      buffer.write(' (Status: $statusCode)');
    }
    if (provider != null) {
      buffer.write(' [Provider: $provider]');
    }
    if (responseBody != null && responseBody!.isNotEmpty) {
      buffer.write('\nResponse: ${responseBody!.length > 200 ? '${responseBody!.substring(0, 200)}...' : responseBody}');
    }
    return buffer.toString();
  }
}

/// Thrown when LLM provider is disabled.
class LLMDisabledException extends LLMException {
  LLMDisabledException()
      : super(message: 'LLM provider is disabled. Enable it in settings.');
}

/// Thrown when LLM API request fails (network, timeout, etc.).
class LLMRequestException extends LLMException {
  final String? url;
  final String? requestBody;

  LLMRequestException({
    required super.message,
    super.statusCode,
    super.responseBody,
    super.provider,
    this.url,
    this.requestBody,
  });
}

/// Thrown when LLM response cannot be parsed.
class LLMParseException extends LLMException {
  final String rawResponse;

  LLMParseException({
    required this.rawResponse,
    super.provider,
  }) : super(
          message: 'Failed to parse LLM response',
          responseBody: rawResponse,
        );
}

/// Thrown when LLM returns no questions.
class LLMNoQuestionsException extends LLMException {
  LLMNoQuestionsException({super.provider})
      : super(message: 'LLM generated no valid questions');
}

/// Thrown when LLM configuration is invalid.
class LLMConfigException extends LLMException {
  LLMConfigException({required String message, super.provider})
      : super(message: 'Configuration error: $message');
}

/// Thrown when connection test fails.
class LLMConnectionException extends LLMException {
  LLMConnectionException({
    required String message,
    super.statusCode,
    super.responseBody,
    super.provider,
  }) : super(message: 'Connection test failed: $message');
}