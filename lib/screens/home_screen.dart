import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../models/difficulty.dart';
import '../models/llm_config.dart';
import '../models/user_info.dart';
import '../providers/quiz_provider.dart';
import '../services/llm_config_service.dart';
import '../services/quiz_storage.dart';
import '../utils/app_styles.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // LLM provider selection
  LLMConfig _llmConfig = LLMConfig(
    provider: LLMProvider.openRouter,
    apiKey: '',
    baseUrl: LLMProvider.openRouter.baseUrl,
    model: LLMProvider.openRouter.defaultModel,
    enabled: true,
  );
  bool _llmConfigLoading = true;

  // User info fields
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  String? _selectedCountry;
  String? _selectedGender;
  int _questionCount = 20;
  bool _showAgeWarning = false;
  final List<String> _countries = [
    'United States',
    'United Kingdom',
    'Canada',
    'Australia',
    'India',
    'Germany',
    'France',
    'Japan',
    'China',
    'Brazil',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _loadLLMConfig();
    _fetchCountry();
  }

  Future<void> _fetchCountry() async {
    try {
      final response = await http
          .get(Uri.parse('https://ipapi.co/json/'))
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final country = data['country_name'] ?? data['country'];
        if (country != null && mounted) {
          setState(() {
            if (!_countries.contains(country)) {
               _countries.insert(0, country);
            }
            _selectedCountry ??= country;
          });
        }
      }
    } catch (e) {
      debugPrint('Failed to fetch country from IP: $e');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    super.dispose();
  }

  Future<void> _loadLLMConfig() async {
    setState(() => _llmConfigLoading = true);
    final config = await LLMConfigService.getCurrentConfig();
    setState(() {
      _llmConfig = config;
      _llmConfigLoading = false;
    });
  }


  /// Starts a new quiz, checking for saved quiz state first.
  Future<void> _startQuiz(BuildContext context) async {
    if (!context.mounted) return;

    // Validate form
    if (!_formKey.currentState!.validate()) {
      // Form validation failed, show error
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields correctly'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Check if there's a saved quiz
    final savedState = await QuizStorage.loadQuizState();
    if (savedState != null && context.mounted) {
      // Show confirmation dialog
      final shouldContinue = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Quiz in Progress'),
          content: const Text(
            'You have a quiz in progress. Starting a new quiz will overwrite it. Do you want to continue?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await QuizStorage.clearQuizState();
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop(true);
                }
              },
              child: Text(
                'Start New',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          ],
        ),
      );
      if (shouldContinue != true) return;
    }

    // Create UserInfo object from form data
    final userInfo = UserInfo(
      name: _nameController.text.trim().isNotEmpty
          ? _nameController.text.trim()
          : null,
      age: int.tryParse(_ageController.text.trim()) ?? 0,
      gender: _selectedGender,
      country: _selectedCountry ?? '',
      questionCount: _questionCount,
      language: 'English', // Default language
      purpose: 'IQ Test', // Default purpose
    );

    if (context.mounted) {
      Navigator.of(context).pushNamed('/loading', arguments: userInfo);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = context.watch<QuizProvider>();
    final selectedDifficulty = quizProvider.selectedDifficulty;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mind Spark IQ Test'),
        centerTitle: true,
        actions: [
          if (!_llmConfigLoading)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: ActionChip(
                visualDensity: VisualDensity.compact,
                avatar: const Icon(Icons.psychology, size: 16),
                label: Text('${_llmConfig.provider.displayName} (${_llmConfig.effectiveModel})'),
                onPressed: () {
                  Navigator.of(context).pushNamed('/llm-provider').then((_) => _loadLLMConfig());
                },
              ),
            ),
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined),
            onPressed: () {
              Navigator.of(context).pushNamed('/achievements');
            },
            tooltip: 'Achievements',
          ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.of(context).pushNamed('/settings').then((_) => _loadLLMConfig());
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh LLM configuration
          await _loadLLMConfig();
          // Force UI update
          setState(() {});
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Check for saved quiz state
              FutureBuilder<Map<String, dynamic>?>(
              future: QuizStorage.loadQuizState(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const SizedBox.shrink();
                }

                if (snapshot.hasData && snapshot.data != null) {
                  final savedState = snapshot.data!;
                  final savedDifficulty =
                      savedState['selectedDifficulty'] as String?;
                  final currentIndex = savedState['currentIndex'] as int? ?? 0;
                  final totalQuestions =
                      (savedState['questions'] as List?)?.length ?? 0;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        color: colorScheme.primaryContainer,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Quiz in Progress',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Difficulty: ${savedDifficulty ?? 'Unknown'}',
                                style: TextStyle(
                                    color: colorScheme.onPrimaryContainer
                                        .withValues(alpha: 0.7)),
                              ),
                              Text(
                                'Progress: ${currentIndex + 1}/$totalQuestions questions',
                                style: TextStyle(
                                    color: colorScheme.onPrimaryContainer
                                        .withValues(alpha: 0.7)),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        final savedState = snapshot.data!;
                                        quizProvider
                                            .restoreFromSavedState(savedState);
                                        if (context.mounted) {
                                          Navigator.of(context)
                                              .pushReplacementNamed('/quiz');
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: colorScheme.secondary,
                                        foregroundColor:
                                            colorScheme.onSecondary,
                                      ),
                                      child: const Text('Continue Quiz'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: Icon(Icons.close,
                                        color: colorScheme.onPrimaryContainer
                                            .withValues(alpha: 0.7)),
                                    onPressed: () async {
                                      await QuizStorage.clearQuizState();
                                      if (context.mounted) {
                                        final quizProvider =
                                            context.read<QuizProvider>();
                                        quizProvider.clearDifficulty();
                                      }
                                    },
                                    tooltip: 'Discard saved quiz',
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 24),
                    ],
                  );
                }

                return const SizedBox.shrink();
              },
            ),

            // AI Provider settings moved to top-right corner

            const Text(
              'Select Difficulty',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: Difficulty.values.map((difficulty) {
                final isSelected = selectedDifficulty == difficulty;
                return FilterChip(
                  label: Text(difficulty.label),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      quizProvider.selectDifficulty(difficulty);
                    } else {
                      quizProvider.clearDifficulty();
                    }
                  },
                  selectedColor: colorScheme.primary,
                  checkmarkColor: Colors.white,
                );
              }).toList(),
            ),
            const SizedBox(height: 40),

            // User Information Section
            Form(
              key: _formKey,
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'User Information',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Name (optional)
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Name (optional)',
                          hintText: 'Enter your name',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          // Name is optional, no validation needed
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Age (mandatory)
                      TextFormField(
                        controller: _ageController,
                        decoration: const InputDecoration(
                          labelText: 'Age *',
                          hintText: 'Enter your age',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Age is required';
                          }
                          final age = int.tryParse(value);
                          if (age == null || age < 5 || age > 120) {
                            return 'Age must be between 5 and 120';
                          }
                          return null;
                        },
                        onChanged: (value) {
                          final age = int.tryParse(value);
                          setState(() {
                            _showAgeWarning = age != null && age < 5;
                          });
                        },
                      ),
                      if (_showAgeWarning)
                        Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            'This app is intended for users aged 5 and above.',
                            style: TextStyle(
                              color: colorScheme.error,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),

                      // Gender (optional)
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Gender (optional)',
                          border: OutlineInputBorder(),
                        ),
                        items: ['Male', 'Female', 'Other', 'Prefer not to say'].map((String gender) {
                          return DropdownMenuItem<String>(
                            value: gender,
                            child: Text(gender),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                           _selectedGender = newValue;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Country (mandatory)
                      Autocomplete<String>(
                        key: ValueKey(_selectedCountry),
                        initialValue: TextEditingValue(text: _selectedCountry ?? ''),
                        optionsBuilder: (TextEditingValue textEditingValue) {
                          if (textEditingValue.text.isEmpty) {
                            return _countries;
                          }
                          return _countries.where((String option) {
                            return option
                                .toLowerCase()
                                .contains(textEditingValue.text.toLowerCase());
                          });
                        },
                        onSelected: (String selection) {
                           _selectedCountry = selection;
                        },
                        fieldViewBuilder: (context, controller, focusNode, onFieldSubmitted) {
                          return TextFormField(
                            controller: controller,
                            focusNode: focusNode,
                            decoration: const InputDecoration(
                              labelText: 'Country *',
                              hintText: 'Search or select your country',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.location_on),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Country is required';
                              }
                              return null;
                            },
                            onChanged: (value) {
                              _selectedCountry = value;
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Number of Questions (mandatory)
                      DropdownButtonFormField<int>(
                        initialValue: _questionCount,
                        decoration: const InputDecoration(
                          labelText: 'Number of Questions *',
                          border: OutlineInputBorder(),
                        ),
                        items: [20, 50, 100].map((count) {
                          return DropdownMenuItem<int>(
                            value: count,
                            child: Text('$count questions'),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _questionCount = value ?? 20;
                          });
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Number of questions is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Required fields are marked with *',
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            if (selectedDifficulty != null)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _startQuiz(context),
                  style: AppStyles.secondaryElevated(context),
                  child: Text(
                    'Generate Questions',
                    style: AppStyles.largeButtonText(context),
                  ),
                ),
              ),
            if (selectedDifficulty == null)
              Padding(
                padding: const EdgeInsets.only(top: 24.0),
                child: Text(
                  'Please select a difficulty level to begin',
                  style: TextStyle(
                      fontSize: 16,
                      color: colorScheme.onSurface.withValues(alpha: 0.6)),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Results',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pushNamed('/quiz-history');
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FutureBuilder<Map<String, int>>(
              future: QuizStorage.loadLastResult(),
              builder: (context, snapshot) {
                if (snapshot.hasData && snapshot.data!['attempts']! > 0) {
                  final lastScore = snapshot.data!['score']!;
                  final attempts = snapshot.data!['attempts']!;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Last Score: $lastScore / $attempts',
                            style: const TextStyle(fontSize: 18),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Total Attempts: $attempts',
                            style: TextStyle(
                                color: colorScheme.onSurface
                                    .withValues(alpha: 0.6)),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return Text(
                  'No previous results yet.',
                  style: TextStyle(
                      color: colorScheme.onSurface.withValues(alpha: 0.6)),
                );
              },
            ),
          ],
          ),
        ),
      ),
    );
  }
}
