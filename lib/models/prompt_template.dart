import 'dart:convert';
import 'package:mind_spark_app/models/category.dart';

class PromptTemplate {
  final String id;
  final String name;
  final String systemPrompt;
  final String userPrompt;
  final int questionsCount;
  final List<Category> categories;
  final String difficulty;
  final DateTime createdAt;

  PromptTemplate({
    String? id,
    this.name = 'IQ & Aptitude Test',
    this.systemPrompt =
        'You are an expert IQ and Aptitude Test Generator specializing in psychometrics, logical reasoning, pattern recognition, quantitative aptitude, verbal reasoning, and spatial visualization. '
            'Your task is to generate high-quality, scientifically valid IQ and aptitude test questions that measure cognitive abilities. '
            'You MUST respond strictly with valid JSON. '
            'The output must be a JSON object containing a single key "questions" mapping to an array of question objects. '
            'Each question object MUST contain exactly these keys: '
            '"question" (string), "options" (array of exactly 4 strings), "correctIndex" (integer 0-3, indicating the right option), '
            '"difficulty" (string), "category" (string), and "explanation" (string).',
    this.userPrompt =
        'Generate {questionsCount} {difficulty} IQ and aptitude test questions covering the following domains: {categories}. '
            'Each question must test cognitive abilities, not general knowledge. '
            'Ensure variety across question types and cognitive skills.',
    this.questionsCount = 10,
    this.categories = const [Category.patterns, Category.sequences, Category.analogy, Category.visualSpatial],
    this.difficulty = 'medium',
    DateTime? createdAt,
  })  : id = id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        createdAt = createdAt ?? DateTime.now();

  String generateUserPrompt({
    int? questionsCount,
    List<Category>? categories,
    String? difficulty,
    Map<String, dynamic>? userParams,
  }) {
    final qCount = questionsCount ?? this.questionsCount;
    final cats = categories ?? this.categories;
    final diff = difficulty ?? this.difficulty;
    
    // Convert categories to display names for the prompt
    final categoryNames = cats.map((c) => c.displayName).toList();
    
    var prompt = userPrompt
        .replaceAll('{questionsCount}', qCount.toString())
        .replaceAll('{categories}', categoryNames.join(', '))
        .replaceAll('{difficulty}', diff);
    
    // Add user parameters to prompt if provided
    if (userParams != null && userParams.isNotEmpty) {
      final userInfo = StringBuffer();
      if (userParams['age'] != null) {
        userInfo.write('Age: ${userParams['age']}. ');
      }
      if (userParams['country'] != null) {
        userInfo.write('Country: ${userParams['country']}. ');
      }
      if (userParams['gender'] != null) {
        userInfo.write('Gender: ${userParams['gender']}. ');
      }
      if (userParams['language'] != null) {
        userInfo.write('Language: ${userParams['language']}. ');
      }
      if (userParams['purpose'] != null) {
        userInfo.write('Purpose: ${userParams['purpose']}. ');
      }
      if (userParams['ageGroup'] != null) {
        userInfo.write('Age Group: ${userParams['ageGroup']}. ');
      }
      if (userParams['questionStyle'] != null) {
        userInfo.write('Question Style: ${userParams['questionStyle']}. ');
      }
      if (userInfo.isNotEmpty) {
        prompt += '\n\nCRITICAL DEMOGRAPHIC CALIBRATION:\n';
        if (userParams['age'] != null) {
          prompt += '- Age (${userParams['age']}): Adapt sentence length, vocabulary complexity, and abstraction level strictly for this age. For young children, use highly concrete, visual concepts. For older adults, ensure sufficient rigor.\n';
        }
        if (userParams['gender'] != null) {
          prompt += '- Gender (${userParams['gender']}): Ensure 100% gender-neutral terminology. Distribute subject matters evenly to avoid traditional gender biases in contexts.\n';
        }
        if (userParams['country'] != null) {
          prompt += '- Country (${userParams['country']}): Remove distinct regional colloquialisms, culture-specific idioms, imperial/metric measurement dependencies, or locally specific nouns. Maintain strict cultural neutrality calibrated for this region.\n';
        }
        prompt += '- Difficulty ($diff): Ensure the complexity of logical steps aligns rigorously with this difficulty level.\n';
        prompt += '\nDo NOT mention the user by name or explicitly echo these demographic details in the generated text.\n';
      }

      // Variety controls — force fresh items every call.
      final sessionSeed = userParams['sessionSeed'];
      final sessionId = userParams['sessionId'];
      final themeHints = userParams['themeHints'];

      final varietyLines = <String>[];
      if (sessionSeed != null) {
        varietyLines.add('sessionSeed=$sessionSeed');
      }
      if (sessionId != null) {
        varietyLines.add('sessionId=$sessionId');
      }
      if (themeHints != null && themeHints.toString().isNotEmpty) {
        varietyLines.add('themePalette: $themeHints');
      }
      if (varietyLines.isNotEmpty) {
        prompt +=
            '\n\nGeneration controls (use internally; do not echo back):\n'
            '${varietyLines.join('\n')}\n\n'
            'VARIETY REQUIREMENTS:\n'
            '- Treat this as a fresh session. Do NOT reuse stems, distractors, '
            'numeric values, sequences, or analogy pairs from any prior response.\n'
            '- Spread themes across the provided themePalette; no two items may '
            'use the same surface theme.\n'
            '- Vary item structure: mix completion, odd-one-out, matrix, '
            'analogy, and transformation formats within the set.\n'
            '- Randomize the position of the correct option across items '
            '(do not bias toward index 0 or 2).';
      }
    }

    return prompt;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'systemPrompt': systemPrompt,
        'userPrompt': userPrompt,
        'questionsCount': questionsCount,
        'categories': categories.map((c) => c.name).toList(),
        'difficulty': difficulty,
        'createdAt': createdAt.toIso8601String(),
      };

  String toJsonString() => jsonEncode(toJson());

  factory PromptTemplate.fromJson(Map<String, dynamic> json) {
    // Parse categories from JSON (list of strings) to Category enum
    List<Category> parseCategories(List<dynamic>? categoryStrings) {
      if (categoryStrings == null) return const [Category.patterns];
      return categoryStrings.map((cat) {
        if (cat is String) {
          return Category.fromString(cat) ?? Category.patterns;
        }
        return Category.patterns;
      }).toList();
    }

    return PromptTemplate(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Custom Template',
      systemPrompt: json['systemPrompt'] as String? ?? '',
      userPrompt: json['userPrompt'] as String? ?? '',
      questionsCount: json['questionsCount'] as int? ?? 5,
      categories: parseCategories(json['categories'] as List<dynamic>?),
      difficulty: json['difficulty'] as String? ?? 'medium',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : DateTime.now(),
    );
  }

  factory PromptTemplate.fromJsonString(String jsonString) {
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return PromptTemplate.fromJson(json);
    } catch (e) {
      return PromptTemplate();
    }
  }

  PromptTemplate copyWith({
    String? id,
    String? name,
    String? systemPrompt,
    String? userPrompt,
    int? questionsCount,
    List<Category>? categories,
    String? difficulty,
    DateTime? createdAt,
  }) {
    return PromptTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      systemPrompt: systemPrompt ?? this.systemPrompt,
      userPrompt: userPrompt ?? this.userPrompt,
      questionsCount: questionsCount ?? this.questionsCount,
      categories: categories ?? this.categories,
      difficulty: difficulty ?? this.difficulty,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}