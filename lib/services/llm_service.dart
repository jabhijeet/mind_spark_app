import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import 'package:mind_spark_app/core/exceptions.dart';
import 'package:mind_spark_app/models/category.dart';
import 'package:mind_spark_app/models/llm_config.dart';
import 'package:mind_spark_app/models/prompt_template.dart';
import 'package:mind_spark_app/models/question.dart';
import 'package:mind_spark_app/models/difficulty.dart';
import 'package:mind_spark_app/services/encryption_service.dart';

/// LLM client. Single upfront call to generate the full quiz.
/// Streaming is used when the provider supports it so the UI can
/// surface per-question progress during generation.
class LLMService {
  static const Duration _requestTimeout = Duration(seconds: 60);
  static const Duration _streamTimeout = Duration(seconds: 120);
  static const int _maxResponseBytes = 2 * 1024 * 1024; // 2 MB cap

  final LLMConfig config;
  final http.Client _client;
  final Random _rng;
  final EncryptionService? _encryptionService;

  /// Current in-flight seed, surfaced into both the prompt and the LLM body
  /// so each call produces a fresh set of items.
  int _currentSeed = 0;

  LLMService({
    required this.config,
    http.Client? client,
    Random? rng,
    EncryptionService? encryptionService,
  })  : _client = client ?? http.Client(),
        _rng = rng ?? Random.secure(),
        _encryptionService = encryptionService;

  /// Generates [count] questions in a single request. When the selected
  /// provider supports token streaming, [onProgress] is invoked with
  /// (received, target) as each complete question is decoded. All questions
  /// are returned only after the stream completes and parses successfully.
  Future<List<Question>> generateQuestions({
    int count = 5,
    List<Category> categories = const [Category.patterns, Category.sequences, Category.analogy, Category.visualSpatial],
    Difficulty difficulty = Difficulty.medium,
    PromptTemplate? promptTemplate,
    Map<String, dynamic>? userParams,
    int maxRetries = 2,
    Duration retryDelay = const Duration(seconds: 1),
    void Function(int received, int target)? onProgress,
  }) async {
    final template = promptTemplate ?? PromptTemplate();

    // Fresh entropy per call — goes into the prompt AND the provider seed.
    _currentSeed = _rng.nextInt(0x7fffffff);
    final themes = _pickThemes(categories, count);
    final enrichedParams = <String, dynamic>{
      ...?userParams,
      'sessionSeed': _currentSeed,
      'sessionId': DateTime.now().microsecondsSinceEpoch,
      'themeHints': themes.join(', '),
    };

    final messages = [
      {'role': 'system', 'content': template.systemPrompt},
      {
        'role': 'user',
        'content': template.generateUserPrompt(
          questionsCount: count,
          categories: categories,
          difficulty: difficulty.name,
          userParams: enrichedParams,
        ),
      },
    ];

    int attempt = 0;
    while (true) {
      try {
        final useStreaming = _providerSupportsStreaming(config.provider);
        final content = useStreaming
            ? await _streamChat(messages, count, onProgress)
            : await _makeLLMRequest(messages);

        final questions = _parseResponseToQuestions(content, difficulty, categories);
        if (questions.isEmpty) {
          throw LLMNoQuestionsException(provider: config.provider.name);
        }
        onProgress?.call(questions.length.clamp(0, count), count);
        return questions.take(count).toList();
      } catch (e) {
        attempt++;
        if (attempt > maxRetries ||
            e is LLMDisabledException ||
            e is LLMConfigException) {
          rethrow;
        }
        await Future.delayed(retryDelay * attempt);
      }
    }
  }

  /// Recommends categories based on user information (age, gender, country, purpose, etc.)
  /// Returns a list of Category enums. Falls back to all categories if LLM fails.
  Future<List<Category>> recommendCategories({
    Map<String, dynamic>? userParams,
    int maxRetries = 2,
    Duration retryDelay = const Duration(seconds: 1),
  }) async {
    final systemPrompt = '''
You are an expert psychometrician specializing in cognitive ability assessment.
Your task is to recommend the most appropriate IQ test question categories for a given user profile.
Available categories are: patterns, sequences, analogy, visualSpatial.
Consider the user's age, gender, country, language, purpose (fun vs assessment), and any performance history.
Return a JSON object with a single key "categories" containing an array of category names (strings).
Example: {"categories": ["patterns", "sequences"]}
''';
    final userPrompt = '''
Please recommend categories for the following user profile:
${userParams != null ? jsonEncode(userParams) : 'No specific user info provided.'}
Return only the JSON object.
''';
    final messages = [
      {'role': 'system', 'content': systemPrompt},
      {'role': 'user', 'content': userPrompt},
    ];

    int attempt = 0;
    while (true) {
      try {
        final content = await _makeLLMRequest(messages);
        final parsed = jsonDecode(content) as Map<String, dynamic>;
        final categoriesList = (parsed['categories'] as List<dynamic>?)
            ?.map((c) => c.toString())
            .where((c) => c.isNotEmpty)
            .map((c) => Category.fromString(c))
            .where((c) => c != null)
            .cast<Category>()
            .toList();
        if (categoriesList != null && categoriesList.isNotEmpty) {
          return categoriesList;
        }
        // fallback to all categories
        return Category.values;
      } catch (e) {
        attempt++;
        if (attempt > maxRetries ||
            e is LLMDisabledException ||
            e is LLMConfigException) {
          // fallback to all categories
          return Category.values;
        }
        await Future.delayed(retryDelay * attempt);
      }
    }
  }

  /// Picks a small rotating set of surface themes so the LLM is nudged
  /// toward different concrete contexts on every call.
  List<String> _pickThemes(List<Category> categories, int count) {
    const pool = <String>[
      'shapes', 'colors', 'animals', 'simple symbols',
      'arrows and directions', 'number patterns', 'letter patterns',
      'odd-one-out sets', 'matrix reasoning', 'analogy pairs',
      'sequences of operations', 'mirror/rotation', 'grouping rules',
      'comparative reasoning', 'abstract symbol chains',
    ];
    final pickCount = min(max(3, count ~/ 3), pool.length);
    final shuffled = List<String>.of(pool)..shuffle(_rng);
    return shuffled.take(pickCount).toList();
  }

  bool _providerSupportsStreaming(LLMProvider p) {
    switch (p) {
      case LLMProvider.openAI:
      case LLMProvider.openRouter:
      case LLMProvider.ollama:
      case LLMProvider.custom:
        return true;
      case LLMProvider.huggingFace:
      case LLMProvider.anthropic:
      case LLMProvider.gemini:
        return false;
    }
  }

  // ---------------- Non-streaming path ----------------

  Future<String> _makeLLMRequest(List<Map<String, String>> messages) async {
    _requireApiKey();
    final uri = _chatEndpoint();
    final requestBody = jsonEncode(_buildRequestBody(messages, streaming: false));

    // Log only the encrypted form so plaintext never leaks to crash reports.
    _debugLogEncrypted('LLM request', requestBody);

    try {
      final response = await _client
          .post(uri, headers: _authHeaders(), body: requestBody)
          .timeout(_requestTimeout);
      _requireOk(response, uri, _safeBody(requestBody));
      _requireBounded(response.bodyBytes.length);
      final jsonResponse = jsonDecode(response.body);
      final content = _extractContent(jsonResponse);

      _debugLogEncrypted('LLM response', content);
      return content;
    } on TimeoutException {
      throw LLMRequestException(
        message: 'Request timed out after ${_requestTimeout.inSeconds}s',
        provider: config.provider.name,
        url: uri.toString(),
        requestBody: _safeBody(requestBody),
      );
    } on http.ClientException catch (e) {
      throw LLMRequestException(
        message: 'Network error: ${e.message}',
        provider: config.provider.name,
        url: uri.toString(),
        requestBody: _safeBody(requestBody),
      );
    } on FormatException catch (e) {
      throw LLMParseException(
        rawResponse: e.source?.toString() ?? 'Invalid JSON',
        provider: config.provider.name,
      );
    }
  }

  // ---------------- Streaming path (SSE / NDJSON) ----------------

  Future<String> _streamChat(
    List<Map<String, String>> messages,
    int target,
    void Function(int received, int target)? onProgress,
  ) async {
    _requireApiKey();
    final uri = _chatEndpoint();
    final bodyMap = _buildRequestBody(messages, streaming: true);
    final requestBody = jsonEncode(bodyMap);

    final request = http.Request('POST', uri)
      ..headers.addAll(_authHeaders())
      ..body = requestBody;

    late final http.StreamedResponse resp;
    try {
      resp = await _client.send(request).timeout(_streamTimeout);
    } on TimeoutException {
      throw LLMRequestException(
        message: 'Stream timed out after ${_streamTimeout.inSeconds}s',
        provider: config.provider.name,
        url: uri.toString(),
        requestBody: requestBody,
      );
    } on http.ClientException catch (e) {
      throw LLMRequestException(
        message: 'Network error: ${e.message}',
        provider: config.provider.name,
        url: uri.toString(),
        requestBody: requestBody,
      );
    }

    if (resp.statusCode != 200) {
      final body = await resp.stream.bytesToString();
      throw LLMRequestException(
        message: _statusMessage(resp.statusCode),
        statusCode: resp.statusCode,
        responseBody: body,
        provider: config.provider.name,
        url: uri.toString(),
        requestBody: requestBody,
      );
    }

    final buffer = StringBuffer();
    int totalBytes = 0;
    int lastReported = 0;

    await for (final chunk in resp.stream
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .timeout(_streamTimeout)) {
      totalBytes += chunk.length;
      if (totalBytes > _maxResponseBytes) {
        throw LLMRequestException(
          message: 'Stream exceeded maximum size',
          provider: config.provider.name,
          url: uri.toString(),
          requestBody: requestBody,
        );
      }

      final piece = _extractStreamPiece(chunk);
      if (piece == null) continue;
      if (piece == _streamDone) break;
      if (piece.isEmpty) continue;

      buffer.write(piece);

      final progress = _countCompleteQuestions(buffer.toString());
      if (progress != lastReported) {
        lastReported = progress;
        onProgress?.call(progress.clamp(0, target), target);
      }
    }

    return buffer.toString();
  }

  static const String _streamDone = '__STREAM_DONE__';

  /// Returns the incremental text delta for a single streamed line, or null
  /// if the line is a keep-alive / unknown format.
  String? _extractStreamPiece(String line) {
    if (line.isEmpty) return null;

    switch (config.provider) {
      case LLMProvider.openAI:
      case LLMProvider.openRouter:
      case LLMProvider.custom:
        // OpenAI-compatible SSE: "data: {...}" or "data: [DONE]"
        if (!line.startsWith('data:')) return null;
        final payload = line.substring(5).trim();
        if (payload.isEmpty) return null;
        if (payload == '[DONE]') return _streamDone;
        try {
          final m = jsonDecode(payload) as Map<String, dynamic>;
          final choices = m['choices'] as List<dynamic>?;
          if (choices == null || choices.isEmpty) return null;
          final delta = (choices.first as Map<String, dynamic>)['delta']
              as Map<String, dynamic>?;
          return delta?['content'] as String?;
        } catch (_) {
          return null;
        }
      case LLMProvider.ollama:
        // Ollama NDJSON: one JSON object per line
        try {
          final m = jsonDecode(line) as Map<String, dynamic>;
          if (m['done'] == true) return _streamDone;
          final msg = m['message'] as Map<String, dynamic>?;
          return msg?['content'] as String?;
        } catch (_) {
          return null;
        }
      case LLMProvider.huggingFace:
      case LLMProvider.anthropic:
      case LLMProvider.gemini:
        return null; // not using streaming path for these
    }
  }

  /// Counts top-level JSON objects that have closed inside an array-in-progress.
  /// Used only for user-facing progress and is intentionally forgiving.
  int _countCompleteQuestions(String text) {
    int depth = 0;
    int completed = 0;
    bool inString = false;
    bool escape = false;
    bool sawArrayOpen = false;

    for (int i = 0; i < text.length; i++) {
      final c = text[i];
      if (escape) {
        escape = false;
        continue;
      }
      if (c == r'\') {
        escape = true;
        continue;
      }
      if (c == '"') {
        inString = !inString;
        continue;
      }
      if (inString) continue;
      if (!sawArrayOpen) {
        if (c == '[') sawArrayOpen = true;
        continue;
      }
      if (c == '{') depth++;
      if (c == '}') {
        depth--;
        if (depth == 0) completed++;
      }
    }
    return completed;
  }

  // ---------------- Shared helpers ----------------

  Uri _chatEndpoint() {
    final base = config.effectiveBaseUrl;
    if (config.provider == LLMProvider.ollama) {
      return Uri.parse('$base/api/chat');
    }
    return Uri.parse('$base/chat/completions');
  }

  Map<String, String> _authHeaders() => {
        'Content-Type': 'application/json',
        if (config.apiKey.isNotEmpty) 'Authorization': 'Bearer ${config.apiKey}',
        if (config.provider == LLMProvider.openRouter) ...{
          'HTTP-Referer': 'https://mindspark.app',
          'X-Title': 'Mind Spark App',
        },
      };

  void _requireApiKey() {
    if (config.provider != LLMProvider.ollama && config.apiKey.isEmpty) {
      throw LLMConfigException(
        message:
            'API key is missing for ${config.provider.displayName}. Please configure it in Settings.',
        provider: config.provider.name,
      );
    }
  }

  void _requireOk(http.Response response, Uri uri, String requestBody) {
    if (response.statusCode == 200) return;
    throw LLMRequestException(
      message: _statusMessage(response.statusCode),
      statusCode: response.statusCode,
      responseBody: response.body,
      provider: config.provider.name,
      url: uri.toString(),
      requestBody: requestBody,
    );
  }

  void _requireBounded(int bytes) {
    if (bytes > _maxResponseBytes) {
      throw LLMRequestException(
        message: 'Response exceeded maximum size',
        provider: config.provider.name,
      );
    }
  }

  String _statusMessage(int statusCode) {
    switch (statusCode) {
      case 401:
        return 'Authentication failed for ${config.provider.displayName}. '
            'Check that your API key is correct and active.';
      case 403:
        return 'Access denied for ${config.provider.displayName}. '
            'You may have exceeded your quota.';
      case 429:
        return 'Rate limit hit for ${config.provider.displayName}. Try again shortly.';
      default:
        return 'LLM API request failed with status $statusCode';
    }
  }

  Map<String, dynamic> _buildRequestBody(
    List<Map<String, String>> messages, {
    required bool streaming,
  }) {
    // Sampling: warm enough to generate fresh items, cool enough to keep
    // answers well-formed. top_p trims the unlikely tail.
    const temperature = 1.0;
    const topP = 0.95;
    const presencePenalty = 0.8; // discourage repeating themes
    const frequencyPenalty = 0.8; // discourage repeating n-grams

    switch (config.provider) {
      case LLMProvider.ollama:
        return {
          'model': config.effectiveModel,
          'messages': messages,
          'stream': streaming,
          'options': {
            'temperature': temperature,
            'top_p': topP,
            'top_k': 50,
            'seed': _currentSeed,
            'repeat_penalty': 1.1,
          },
        };
      case LLMProvider.huggingFace:
        return {
          'inputs': messages.last['content'],
          'parameters': {
            'max_new_tokens': 4096,
            'temperature': temperature,
            'top_p': topP,
            'top_k': 50,
            'do_sample': true,
            'seed': _currentSeed,
          },
        };
      case LLMProvider.openRouter:
      case LLMProvider.openAI:
      case LLMProvider.custom:
        return {
          'model': config.effectiveModel,
          'messages': messages,
          'max_tokens': 4096,
          'temperature': temperature,
          'top_p': topP,
          'top_k': 50,
          'presence_penalty': presencePenalty,
          'frequency_penalty': frequencyPenalty,
          'seed': _currentSeed,
          if (streaming) 'stream': true,
          'response_format': {'type': 'json_object'},
        };
      case LLMProvider.anthropic:
        return {
          'model': config.effectiveModel,
          'messages': messages,
          'max_tokens': 4096,
          'temperature': temperature,
          'top_p': topP,
          'top_k': 50,
          if (streaming) 'stream': true,
        };
      case LLMProvider.gemini:
        return {
          'model': config.effectiveModel,
          'messages': messages,
          'max_tokens': 4096,
          'temperature': temperature,
          'top_p': topP,
          'top_k': 50,
          if (streaming) 'stream': true,
          'response_format': {'type': 'json_object'},
        };
    }
  }

  String _extractContent(dynamic jsonResponse) {
    try {
      switch (config.provider) {
        case LLMProvider.ollama:
          return (jsonResponse as Map<String, dynamic>)['message']['content']
                  as String? ??
              '';
        case LLMProvider.huggingFace:
          return (jsonResponse as List<dynamic>)[0]['generated_text'] as String? ??
              '';
        case LLMProvider.openRouter:
        case LLMProvider.openAI:
          return (jsonResponse as Map<String, dynamic>)['choices'][0]['message']
                  ['content'] as String? ??
              '';
        case LLMProvider.anthropic:
          return (jsonResponse as Map<String, dynamic>)['content'][0]['text']
                  as String? ??
              '';
        case LLMProvider.gemini:
          return (jsonResponse as Map<String, dynamic>)['candidates'][0]['content']
                  ['parts'][0]['text'] as String? ??
              '';
        case LLMProvider.custom:
          return (jsonResponse as Map<String, dynamic>)['text'] as String? ?? '';
      }
    } catch (e) {
      throw LLMParseException(
        rawResponse: jsonResponse.toString(),
        provider: config.provider.name,
      );
    }
  }

  /// Extracts a JSON array of question objects from LLM output, tolerating
  /// markdown fences, preamble text, and object-wrapped payloads.
  static String _extractJsonArray(String response) {
    var text = response.trim();
    if (text.startsWith('```')) {
      final firstNewline = text.indexOf('\n');
      if (firstNewline != -1) text = text.substring(firstNewline + 1);
    }
    if (text.endsWith('```')) {
      text = text.substring(0, text.length - 3).trim();
    }

    // If the model wrapped the array in an object like {"questions":[...]},
    // try to reach into known keys.
    try {
      final parsed = jsonDecode(text);
      if (parsed is List) return jsonEncode(parsed);
      if (parsed is Map<String, dynamic>) {
        for (final key in const ['questions', 'items', 'data']) {
          final v = parsed[key];
          if (v is List) return jsonEncode(v);
        }
      }
    } catch (_) {
      // fall through to substring extraction
    }

    final start = text.indexOf('[');
    if (start != -1) {
      // Try standard extraction first
      final end = text.lastIndexOf(']');
      if (end > start) {
        final substring = text.substring(start, end + 1);
        try {
          final parsed = jsonDecode(substring);
          if (parsed is List) return substring;
        } catch (_) {}
      }

      // Fallback: Model response might be truncated due to max_tokens.
      // Slice up to the last closed object '}' and close the array.
      final lastObjClose = text.lastIndexOf('}');
      if (lastObjClose > start) {
        final truncatedSubstring = '${text.substring(start, lastObjClose + 1)}]';
        try {
          final parsed = jsonDecode(truncatedSubstring);
          if (parsed is List) return truncatedSubstring;
        } catch (_) {}
      }
    }
    return text;
  }

  List<Question> _parseResponseToQuestions(
    String response,
    Difficulty difficulty,
    List<Category> categories,
  ) {
    List<dynamic> items;
    try {
      final sanitized = _extractJsonArray(response);
      final decoded = jsonDecode(sanitized);
      if (decoded is! List) {
        throw LLMParseException(
          rawResponse: response,
          provider: config.provider.name,
        );
      }
      items = decoded;
    } on FormatException {
      throw LLMParseException(
        rawResponse: response,
        provider: config.provider.name,
      );
    }

    final batchStamp = DateTime.now().millisecondsSinceEpoch;
    final out = <Question>[];
    for (int i = 0; i < items.length; i++) {
      final raw = items[i];
      if (raw is! Map<String, dynamic>) continue;
      final q = _questionFromMap(raw, batchStamp, i, difficulty, categories);
      if (q != null) out.add(q);
    }

    if (out.isEmpty) {
      throw LLMParseException(
        rawResponse: response,
        provider: config.provider.name,
      );
    }
    return out;
  }

  Question? _questionFromMap(
    Map<String, dynamic> item,
    int batchStamp,
    int index,
    Difficulty defaultDifficulty,
    List<Category> categories,
  ) {
    final text = (item['question'] ?? item['text']) as String?;
    final optionsRaw = item['options'];
    if (text == null || text.trim().isEmpty || optionsRaw is! List) return null;

    final options = optionsRaw.map((e) => e?.toString() ?? '').toList();
    if (options.length < 2) return null;

    int correctIndex = -1;
    final answerText = item['correctAnswerText']?.toString();
    if (answerText != null && answerText.trim().isNotEmpty) {
      correctIndex = options.indexWhere((opt) => opt.trim() == answerText.trim());
      if (correctIndex == -1) {
        correctIndex = options.indexWhere((opt) => 
          opt.toLowerCase().contains(answerText.toLowerCase()) || 
          answerText.toLowerCase().contains(opt.toLowerCase())
        );
      }
    }
    
    if (correctIndex == -1 && item['correctIndex'] is int) {
      correctIndex = item['correctIndex'];
    }

    if (correctIndex < 0 || correctIndex >= options.length) {
      return null;
    }

    final diffStr = (item['difficulty'] as String?)?.toLowerCase();
    final difficulty = Difficulty.values.firstWhere(
      (d) => d.name == diffStr,
      orElse: () => defaultDifficulty,
    );

    final catStr = (item['category'] as String?)?.toLowerCase();
    final category = Category.fromString(catStr) ??
        (categories.isNotEmpty ? categories.first : Category.patterns);

    return Question(
      id: 'q${batchStamp}_$index',
      text: text,
      options: options,
      correctIndex: correctIndex,
      difficulty: difficulty,
      category: category,
      explanation: item['explanation'] as String?,
    );
  }

  /// Quick sanity check against the configured provider.
  Future<bool> testConnection() async {
    try {
      final probeMessages = [
        {'role': 'user', 'content': 'ping'}
      ];
      await _client
          .post(
            _chatEndpoint(),
            headers: _authHeaders(),
            body: jsonEncode(_buildRequestBody(probeMessages, streaming: false)),
          )
          .timeout(const Duration(seconds: 15));
      return true;
    } on TimeoutException {
      throw LLMConnectionException(
        message: 'Connection test timed out',
        provider: config.provider.name,
      );
    } on http.ClientException catch (e) {
      throw LLMConnectionException(
        message: 'Network error: ${e.message}',
        provider: config.provider.name,
      );
    } catch (e) {
      throw LLMConnectionException(
        message: 'Unexpected error: $e',
        provider: config.provider.name,
      );
    }
  }

  // ---- Encryption helpers ----

  /// Returns the encrypted form of [body] if encryption is available,
  /// otherwise returns a redacted placeholder. This ensures plaintext
  /// payloads never appear in exception messages or crash logs.
  String _safeBody(String body) {
    final enc = _encryptionService;
    if (enc != null && enc.isReady) {
      return enc.encryptPayload(body);
    }
    return '[redacted – ${body.length} chars]';
  }

  /// Logs [label] with an encrypted (or redacted) version of [payload]
  /// so that debug output never contains plaintext prompts / responses.
  void _debugLogEncrypted(String label, String payload) {
    final enc = _encryptionService;
    if (enc != null && enc.isReady) {
      debugPrint('$label (encrypted): ${enc.encryptPayload(payload).substring(0, 40)}…');
    } else {
      debugPrint('$label: [redacted – ${payload.length} chars]');
    }
  }

  void dispose() => _client.close();
}
