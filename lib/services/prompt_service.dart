import 'package:mind_spark_app/models/category.dart';
import 'package:mind_spark_app/models/prompt_template.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Prompts and templates for the single upfront question-generation call.
/// No evaluator / report prompts — those paths are fully on-device now.
class PromptService {
  static const String _defaultSystemPrompt = '''
You are an expert IQ and aptitude test item writer specialising in psychometrics,
logical reasoning, pattern recognition, quantitative aptitude, verbal reasoning,
and spatial visualisation.

HARD RULES — follow every one:
1. Return ONLY a raw JSON object with a top-level "questions" array. No prose,
   no markdown, no code fences. Shape:
   {
     "questions": [
       {
         "question": "string — the full stem, solvable from the text alone",
         "options": ["string", "string", "string", "string"],
         "correctAnswerText": "string — exact text of the correct option. Do NOT use an index",
         "explanation": "string — brief reasoning explicitly quoting the correctAnswerText",
         "difficulty": "easy | medium | hard",
         "category": "patterns | sequences | analogy | visualSpatial",
         "mediaType": "image | audio | video | none",
         "mediaUrl": "string — direct URL to public media file (e.g., Wikimedia Commons). Omit if no media."
       }
     ]
   }
2. Exactly 4 options. correctAnswerText must precisely match one element in the options array.
3. Media Support: If a question describes a visual, audio, or video scenario, set `mediaType` appropriately and provide a valid, reliable public `mediaUrl` (e.g., direct links from Wikimedia Commons or similar open sites). If no media is needed, use `none` or omit it. DO NOT hallucinate broken URLs.
4. Do NOT test general knowledge (history, geography, pop culture, trivia).
   Items must be solvable purely from reasoning on the stem or media provided.
4. Each item must have exactly one defensible correct answer; distractors must
   be plausible but unambiguously wrong.
5. MATHEMATICAL & LOGICAL ACCURACY: Ensure all mathematical calculations and logic are 100% correct. Before providing the explanation, solve the problem step-by-step internally to verify that `correctAnswerText` is definitively the only correct answer.
6. Difficulty calibration:
   - easy: one transformation/step, short stem.
   - medium: two to three steps, or combined patterns.
   - hard: four or more steps, abstract rule induction, subtle distractors.
7. Age calibration (use the provided age):
   - 5–6 (early): concrete, short stems, simple language, no reading-heavy items.
   - 7–12 (elementary): mixed concrete/abstract, moderate complexity.
   - 13+ (teen/adult): abstract reasoning, denser stems permitted.
8. No personally identifying references. No culturally narrow references.
   Do not echo user name, age, or location inside any item.

DIVERSITY RULES — non-negotiable:
8. Treat each call as a brand-new session. Never reuse stems, numeric values,
   analogy pairs, or sequences across items in the set.
9. Distribute the position of the correctAnswerText uniformly across the options array
   — do NOT always make the first or third option the correct one.
10. Mix item formats within the set (completion, odd-one-out, analogy,
    transformation, matrix reasoning).
11. If a sessionSeed is provided, use it as an internal entropy source — do not
    print it back.
''';

  static const String _defaultUserPromptTemplate = '''
Generate {questionsCount} {difficulty} IQ/aptitude items covering: {categories}.

Rules: see system message. Output ONLY the JSON object.
''';

  static PromptTemplate get defaultTemplate => PromptTemplate(
        name: 'IQ & Aptitude Test',
        systemPrompt: _defaultSystemPrompt,
        userPrompt: _defaultUserPromptTemplate,
        questionsCount: 10,
        categories: const [
          Category.patterns,
          Category.analogy,
          Category.sequences,
          Category.visualSpatial,
        ],
        difficulty: 'medium',
      );

  static List<PromptTemplate> get builtInTemplates => [
        defaultTemplate,
        PromptTemplate(
          name: 'Logical Reasoning',
          systemPrompt: _defaultSystemPrompt,
          userPrompt:
              'Generate {questionsCount} {difficulty} logical reasoning items '
              '(sequences, analogies, syllogisms, rule induction). Output ONLY the JSON object.',
          questionsCount: 10,
          categories: const [Category.patterns],
          difficulty: 'medium',
        ),
        PromptTemplate(
          name: 'Verbal Reasoning',
          systemPrompt: _defaultSystemPrompt,
          userPrompt:
              'Generate {questionsCount} {difficulty} verbal reasoning items '
              '(vocabulary-free analogies, sentence logic). Output ONLY the JSON object.',
          questionsCount: 8,
          categories: const [Category.analogy],
          difficulty: 'medium',
        ),
        PromptTemplate(
          name: 'Numerical Reasoning',
          systemPrompt: _defaultSystemPrompt,
          userPrompt:
              'Generate {questionsCount} {difficulty} numerical reasoning items '
              '(arithmetic patterns, ratios, series). Output ONLY the JSON object.',
          questionsCount: 7,
          categories: const [Category.sequences],
          difficulty: 'medium',
        ),
        PromptTemplate(
          name: 'Spatial Reasoning',
          systemPrompt: _defaultSystemPrompt,
          userPrompt:
              'Generate {questionsCount} {difficulty} spatial reasoning items '
              '(pattern completion, rotations, figure analysis, described in text). '
              'Output ONLY the JSON object.',
          questionsCount: 6,
          categories: const [Category.visualSpatial],
          difficulty: 'hard',
        ),
        PromptTemplate(
          name: 'Mixed IQ Test (All Categories)',
          systemPrompt: _defaultSystemPrompt,
          userPrompt:
              'Generate {questionsCount} {difficulty} mixed items balanced across '
              'Logical, Verbal, Numerical, Spatial. Output ONLY the JSON object.',
          questionsCount: 15,
          categories: const [
            Category.patterns,
            Category.analogy,
            Category.sequences,
            Category.visualSpatial,
          ],
          difficulty: 'medium',
        ),
      ];

  static Future<void> saveCustomTemplate(PromptTemplate template) async {
    final prefs = await SharedPreferences.getInstance();
    final templates = prefs.getStringList('custom_prompt_templates') ?? [];
    templates.add(template.toJsonString());
    await prefs.setStringList('custom_prompt_templates', templates);
  }

  static Future<List<PromptTemplate>> loadCustomTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final templates = prefs.getStringList('custom_prompt_templates') ?? [];
    return templates
        .map((json) => PromptTemplate.fromJsonString(json))
        .whereType<PromptTemplate>()
        .toList();
  }

  static Future<void> deleteCustomTemplate(String templateId) async {
    final prefs = await SharedPreferences.getInstance();
    final templates = prefs.getStringList('custom_prompt_templates') ?? [];
    templates.removeWhere((json) {
      final template = PromptTemplate.fromJsonString(json);
      return template.id == templateId;
    });
    await prefs.setStringList('custom_prompt_templates', templates);
  }

  static String generatePrompt(
    PromptTemplate template, {
    int? questionsCount,
    List<Category>? categories,
    String? difficulty,
  }) =>
      template.generateUserPrompt(
        questionsCount: questionsCount,
        categories: categories,
        difficulty: difficulty,
      );
}
