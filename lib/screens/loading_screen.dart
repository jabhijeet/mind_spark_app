import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_info.dart';
import '../models/category.dart';
import '../providers/quiz_provider.dart';
import '../services/agent_manager.dart';
import '../services/llm_config_service.dart';
import '../services/quiz_storage.dart';
import '../core/exceptions.dart';

class LoadingScreen extends StatefulWidget {
  const LoadingScreen({super.key});

  @override
  State<LoadingScreen> createState() => _LoadingScreenState();
}

class _LoadingScreenState extends State<LoadingScreen> {
  bool _isLoading = true;
  String _status = 'Preparing...';
  String? _error;
  int _received = 0;
  int _target = 0;
  bool _isReady = false;
  bool _isTimedQuiz = false;
  int _quizDurationMinutes = 10;

  double get _progress {
    if (_target <= 0) return 0.0;
    return (_received / _target).clamp(0.0, 1.0);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _generateQuestions());
  }

  Future<void> _generateQuestions() async {
    setState(() {
      _isLoading = true;
      _error = null;
      _received = 0;
      _target = 0;
      _status = 'Loading configuration...';
    });

    try {
      final args = ModalRoute.of(context)!.settings.arguments;
      if (args is! UserInfo) throw Exception('No user information provided');
      final userInfo = args;

      final quizProvider = context.read<QuizProvider>();
      final difficulty = quizProvider.selectedDifficulty;
      if (difficulty == null) throw Exception('No difficulty selected');

      _setStatus('Loading LLM configuration...');
      final llmConfig = await LLMConfigService.getCurrentConfig();

      _setStatus('Initializing agents...');
      final agentManager = AgentManager();
      await agentManager.initialize(llmConfig: llmConfig, userInfo: userInfo);
      
      // Pass agent manager to quiz provider for LLM-based evaluation
      quizProvider.setAgentManager(agentManager);

      _setStatus('Getting recommended categories...');
      final List<Category> categories = await agentManager.recommendCategories();
      debugPrint('Using recommended categories: $categories');

      setState(() {
        _target = userInfo.questionCount;
        _status = 'Generating questions...';
      });

      final questions = await agentManager.generateQuestions(
        count: userInfo.questionCount,
        difficulty: difficulty,
        categories: categories,
        onProgress: (received, target) {
          if (!mounted) return;
          setState(() {
            _received = received;
            _target = target;
            _status = 'Generating questions ($received/$target)...';
          });
        },
      );

      if (questions.isEmpty) {
        throw LLMNoQuestionsException(provider: llmConfig.provider.name);
      }

      _setStatus('Finalizing...');
      quizProvider.setQuestions(questions);
      quizProvider.userInfo = userInfo;

      try {
        await QuizStorage.saveQuestions(questions);
      } catch (e) {
        debugPrint('Failed to cache questions: $e');
      }

      try {
        final prefs = await SharedPreferences.getInstance();
        if (mounted) {
          setState(() {
            _isTimedQuiz = prefs.getBool('isTimedQuiz') ?? false;
            _quizDurationMinutes = prefs.getInt('quizDurationMinutes') ?? 10;
            _isLoading = false;
            _isReady = true;
          });
        }
      } catch (e) {
        debugPrint('Failed to load timer settings: $e');
        if (mounted) {
           setState(() {
             _isLoading = false;
             _isReady = true;
           });
        }
      }
    } catch (e) {
      final (msg, title) = _mapError(e);
      debugPrint('Loading failure: $e');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = msg;
        _status = title;
      });
    }
  }

  void _setStatus(String s) {
    if (!mounted) return;
    setState(() => _status = s);
  }

  Future<void> _startQuiz() async {
    final quizProvider = context.read<QuizProvider>();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isTimedQuiz', _isTimedQuiz);
      await prefs.setInt('quizDurationMinutes', _quizDurationMinutes);
      
      if (_isTimedQuiz) {
        quizProvider.setupTimer(_quizDurationMinutes * 60);
      } else {
        quizProvider.isTimed = false;
        quizProvider.totalTimeSeconds = null;
        quizProvider.remainingTime = null;
      }
    } catch (e) {
      debugPrint('Failed to save timer settings: $e');
    }

    // Mark the quiz start time for accurate time tracking
    quizProvider.markQuizStart();

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed('/quiz');
  }

  (String, String) _mapError(Object e) {
    if (e is LLMDisabledException) {
      return ('LLM is disabled. Enable it in Settings and try again.', 'LLM Disabled');
    }
    if (e is LLMConfigException) {
      return (e.message, 'Configuration Error');
    }
    if (e is LLMRequestException) {
      return (
        'Failed to reach the LLM provider. Check your connection and API key.',
        'Connection Failed',
      );
    }
    if (e is LLMParseException) {
      return (
        'The LLM response could not be understood. Try again.',
        'Response Error',
      );
    }
    if (e is LLMNoQuestionsException) {
      return ('No valid questions were generated. Try again.', 'No Questions');
    }
    if (e is LLMConnectionException) {
      return ('Cannot connect to the LLM service.', 'Connection Error');
    }
    return ('Unexpected error: $e', 'Error');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Preparing Your Test')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoading) ...[
                SizedBox(
                  height: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        height: 100,
                        width: 100,
                        child: CircularProgressIndicator(
                          value: (_target > 0 && _received > 0) ? _progress : null,
                          strokeWidth: 8,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.15),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Theme.of(context).primaryColor,
                          ),
                        ),
                      ),
                      Text(
                        _target > 0
                            ? '${(_progress * 100).toInt()}%'
                            : '...',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                LinearProgressIndicator(
                  value: (_target > 0 && _received > 0) ? _progress : null,
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.15),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 24),
                Text(
                  _status,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: Theme.of(context).colorScheme.error,
                      ),
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ] else if (_isReady) ...[
                const Icon(
                  Icons.check_circle_outline,
                  size: 80,
                  color: Colors.green,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Questions Generated!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                // Timer Settings Section
                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Timer Settings',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Switch(
                              value: _isTimedQuiz,
                              onChanged: (value) {
                                setState(() {
                                  _isTimedQuiz = value;
                                });
                              },
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Text(
                                'Enable timed quiz',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ],
                        ),
                        if (_isTimedQuiz) ...[
                          const SizedBox(height: 16),
                          const Text(
                            'Quiz Duration (minutes)',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Slider(
                            value: _quizDurationMinutes.toDouble(),
                            min: 1,
                            max: 30,
                            divisions: 29,
                            label: '$_quizDurationMinutes minutes',
                            onChanged: (value) {
                              setState(() {
                                _quizDurationMinutes = value.round();
                              });
                            },
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('1 min',
                                  style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface
                                          .withValues(alpha: 0.6))),
                              Text('$_quizDurationMinutes min',
                                  style:
                                      const TextStyle(fontWeight: FontWeight.bold)),
                              Text('30 min',
                                  style: TextStyle(
                                      color: Theme.of(context).colorScheme.onSurface
                                          .withValues(alpha: 0.6))),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _startQuiz,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      foregroundColor: Theme.of(context).colorScheme.onSecondary,
                    ),
                    child: const Text(
                      'Start Quiz',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ] else if (_error != null) ...[
                Icon(
                  Icons.error_outline,
                  size: 80,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 24),
                Text(
                  _status,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(
                    fontSize: 16,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Go Back'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _generateQuestions,
                  child: const Text('Try Again'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
