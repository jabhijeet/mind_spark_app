import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/difficulty.dart';
import '../models/question.dart';
import '../models/user_info.dart';
import '../services/agent_manager.dart';
import '../services/evaluation_service.dart';
import '../services/feedback_service.dart';
import '../services/iq_calculator.dart';
import '../services/irt_scoring_service.dart';
import '../services/quiz_storage.dart';
import 'adaptive_difficulty_provider.dart';

class QuizProvider extends ChangeNotifier {
  static const EvaluationService _evaluator = EvaluationService();
  AgentManager? _agentManager;

  List<Question> _allQuestions;
  Difficulty? _selectedDifficulty;

  List<Question> get questions => _selectedDifficulty == null
      ? _allQuestions
      : _allQuestions.where((q) => q.difficulty == _selectedDifficulty).toList();

  int currentIndex = 0;
  int? iqScore;

  int get score {
    int currentScore = 0;
    for (final q in questions) {
      if (answers.containsKey(q.id) && answers[q.id] == q.correctIndex) {
        currentScore++;
      }
    }
    return currentScore;
  }

  final Map<String, int> answers = {};
  final Map<String, EvaluationResult> evaluationResults = {};

  bool _isSubmitted = false;

  UserInfo? _userInfo;
  UserInfo? get userInfo => _userInfo;
  set userInfo(UserInfo? info) {
    _userInfo = info;
    notifyListeners();
  }

  DateTime? _quizStartTime;
  int _totalElapsedSecondsBeforePause = 0;

  int get elapsedSeconds {
    if (_quizStartTime == null) return _totalElapsedSecondsBeforePause;
    return _totalElapsedSecondsBeforePause +
        DateTime.now().difference(_quizStartTime!).inSeconds;
  }

  int get totalTimeTakenSeconds => elapsedSeconds;

  void markQuizStart() {
    _quizStartTime ??= DateTime.now();
  }

  // Timer
  int? totalTimeSeconds;
  int? remainingTime;
  bool isTimed = false;
  Timer? _timer;
  bool get isTimerRunning => _timer != null && _timer!.isActive;

  bool _isPaused = false;
  bool get isPaused => _isPaused;

  // Re-entrancy guard on answer()
  bool _answering = false;

  String get formattedRemainingTime {
    if (remainingTime == null || remainingTime! < 0) return '';
    final m = (remainingTime! ~/ 60).toString().padLeft(2, '0');
    final s = (remainingTime! % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  int get remainingMinutes {
    if (remainingTime == null || remainingTime! < 0) return 0;
    return (remainingTime! / 60).ceil();
  }

  String get formattedTimeWithMinutes {
    if (remainingTime == null || remainingTime! < 0) return '';
    final m = remainingTime! ~/ 60;
    final s = remainingTime! % 60;
    final label = m == 1 ? 'minute' : 'minutes';
    return '$m:${s.toString().padLeft(2, '0')} ($m $label remaining)';
  }

  QuizProvider([List<Question>? questions]) : _allQuestions = questions ?? [];

  /// Set the agent manager for LLM-based evaluation
  void setAgentManager(AgentManager agentManager) {
    _agentManager = agentManager;
  }

  void setQuestions(List<Question> newQuestions) {
    _allQuestions = newQuestions;
    reset();
    notifyListeners();
  }

  bool restoreFromSavedState(Map<String, dynamic> state) {
    try {
      final questionsJson = state['questions'] as List<dynamic>;
      _allQuestions = questionsJson
          .map((q) => Question.fromJson(q as Map<String, dynamic>))
          .toList();

      currentIndex = state['currentIndex'] as int;
      _isSubmitted = state['isSubmitted'] as bool? ?? false;

      final answersMap = state['answers'] as Map<String, dynamic>;
      answers
        ..clear()
        ..addAll(answersMap.map((k, v) => MapEntry(k, v as int)));

      final diffName = state['selectedDifficulty'] as String?;
      _selectedDifficulty = diffName == null
          ? null
          : Difficulty.values.firstWhere(
              (d) => d.name == diffName,
              orElse: () => Difficulty.medium,
            );

      isTimed = state['isTimed'] as bool;
      remainingTime = state['remainingTime'] as int?;
      totalTimeSeconds = state['totalTimeSeconds'] as int?;
      _totalElapsedSecondsBeforePause =
          state['totalElapsedSecondsBeforePause'] as int? ?? 0;

      _isPaused = false;
      _quizStartTime ??= DateTime.now();

      notifyListeners();
      return true;
    } catch (_) {
      reset();
      return false;
    }
  }

  void selectDifficulty(Difficulty difficulty) {
    _selectedDifficulty = difficulty;
    reset();
    notifyListeners();
  }

  void clearDifficulty() {
    _selectedDifficulty = null;
    reset();
    notifyListeners();
  }

  void jumpToQuestion(int index) {
    if (index >= 0 && index < questions.length && !_isPaused && !isFinished) {
      currentIndex = index;
      notifyListeners();
    }
  }

  void submitQuiz() {
    if (_isSubmitted) return;
    _isSubmitted = true;
    _timer?.cancel();
    notifyListeners();
  }

  Difficulty? get selectedDifficulty => _selectedDifficulty;

  /// Records the user's selection for the current question.
  ///
  /// [index] is the selected option index, or -1 for "no answer" (timeout).
  /// Fully local evaluation — no network calls.
  Future<void> answer(int index, {BuildContext? context}) async {
    if (_answering || _isPaused || isFinished) return;
    _answering = true;
    try {
      final q = questions[currentIndex];
      final selected = (index >= 0 && index < q.options.length) ? index : -1;

      EvaluationResult result;
      
      // Use agent manager for evaluation if available, otherwise use local evaluator
      if (_agentManager != null) {
        try {
          result = await _agentManager!.evaluateAnswer(
            question: q,
            selectedIndex: selected,
          );
        } catch (e) {
          // If agent manager fails, fall back to local evaluator
          debugPrint('Agent manager evaluation failed, using local fallback: $e');
          result = _evaluator.evaluate(question: q, selectedIndex: selected);
        }
      } else {
        result = _evaluator.evaluate(question: q, selectedIndex: selected);
      }

      evaluationResults[q.id] = result;
      answers[q.id] = selected;

      // Provide haptic and sound feedback
      final feedbackService = FeedbackService();
      if (result.correct) {
        feedbackService.correctAnswerFeedback();
      } else {
        feedbackService.incorrectAnswerFeedback();
      }

      if (context != null && context.mounted) _updateAdaptiveDifficulty(context, q, result);

      if (currentIndex < questions.length - 1) {
        currentIndex++;
      }
      notifyListeners();
    } finally {
      _answering = false;
    }
  }

  void clearAnswer(String questionId) {
    if (answers.containsKey(questionId)) {
      answers.remove(questionId);
      evaluationResults.remove(questionId);
      notifyListeners();
    }
  }


  void _updateAdaptiveDifficulty(
    BuildContext context,
    Question question,
    EvaluationResult result,
  ) {
    try {
      final adaptive = Provider.of<AdaptiveDifficultyProvider>(context, listen: false);
      adaptive.recordAnswer(
        questionId: question.id,
        isCorrect: result.correct,
        questionDifficulty: question.difficulty,
      );
    } catch (e) {
      debugPrint('Adaptive difficulty update skipped: $e');
    }
  }

  bool get isFinished => _isSubmitted;

  /// Computes IQ from the evaluation results collected during the quiz.
  /// Uses IRT when mixed difficulties are present; CTT otherwise.
  void calculateIQScore() {
    if (questions.isEmpty) {
      iqScore = null;
      return;
    }

    final fullResults = <EvaluationResult>[];
    for (final q in questions) {
      if (evaluationResults.containsKey(q.id)) {
        fullResults.add(evaluationResults[q.id]!);
      } else {
        fullResults.add(EvaluationResult(
          correct: false,
          reason: 'No answer provided.',
          questionDifficulty: q.difficulty,
          category: q.category,
        ));
      }
    }

    if (fullResults.isEmpty) {
      iqScore = null;
      notifyListeners();
      return;
    }

    final distinctDifficulties =
        fullResults.map((r) => r.questionDifficulty).toSet();

    if (fullResults.length >= 3 && distinctDifficulties.length >= 2) {
      final irtResponses = fullResults
          .map((r) => IRTResponse(
                difficulty: r.questionDifficulty.name,
                correct: r.correct,
                category: r.category?.name,
              ))
          .toList();
      iqScore = IQCalculator.calculateIQIRT(irtResponses);
    } else {
      iqScore = IQCalculator.calculateIQWeighted(
        fullResults
            .map((r) => (
                  difficulty: r.questionDifficulty.name,
                  correct: r.correct,
                ))
            .toList(),
      );
    }
    notifyListeners();
  }

  String getIQInterpretation() =>
      iqScore == null ? '' : IQCalculator.interpretIQ(iqScore!);

  String getIQDescription() =>
      iqScore == null ? '' : IQCalculator.getIQDescription(iqScore!);

  double getIQPercentile() =>
      iqScore == null ? 0.0 : IQCalculator.calculatePercentile(iqScore!);

  void setupTimer(int totalSeconds) {
    totalTimeSeconds = totalSeconds;
    remainingTime = totalSeconds;
    isTimed = true;
    notifyListeners();
  }

  void startTimer() {
    if (!isTimed || remainingTime == null || remainingTime! <= 0) return;
    _quizStartTime ??= DateTime.now();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remainingTime == null || remainingTime! <= 0) {
        t.cancel();
        _timer = null;
        // Fire timeout handling without blocking the tick callback.
        unawaited(_handleTimeout());
        return;
      }
      remainingTime = remainingTime! - 1;
      notifyListeners();
    });
    notifyListeners();
  }

  void pauseTimer() {
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void pauseQuiz() {
    if (_isPaused) return;
    _isPaused = true;
    pauseTimer();

    if (_quizStartTime != null) {
      _totalElapsedSecondsBeforePause +=
          DateTime.now().difference(_quizStartTime!).inSeconds;
      _quizStartTime = null;
    }

    QuizStorage.saveQuizState(
      questions: questions,
      currentIndex: currentIndex,
      score: score,
      answers: answers,
      selectedDifficulty: selectedDifficulty,
      isTimed: isTimed,
      totalTimeSeconds: totalTimeSeconds,
      remainingTime: remainingTime,
      totalElapsedSecondsBeforePause: _totalElapsedSecondsBeforePause,
      isSubmitted: _isSubmitted,
    ).catchError((Object e) {
      debugPrint('Failed to persist quiz state: $e');
    });
    notifyListeners();
  }

  void resumeQuiz() {
    if (!_isPaused) return;
    _isPaused = false;
    _quizStartTime = DateTime.now();
    if (isTimed && remainingTime != null && remainingTime! > 0) {
      startTimer();
    }
    notifyListeners();
  }

  void resetTimer() {
    _timer?.cancel();
    _timer = null;
    remainingTime = totalTimeSeconds;
    notifyListeners();
  }

  Future<void> _handleTimeout() async {
    for (final q in questions) {
      if (!answers.containsKey(q.id)) {
        answers[q.id] = -1;
      }
    }
    submitQuiz();
  }

  void reset() {
    currentIndex = 0;
    _isSubmitted = false;
    iqScore = null;
    answers.clear();
    evaluationResults.clear();
    _timer?.cancel();
    _timer = null;
    remainingTime = totalTimeSeconds;
    _isPaused = false;
    _quizStartTime = null;
    _totalElapsedSecondsBeforePause = 0;
    // Don't clear _userInfo - it should persist across quiz sessions
    // _userInfo = null;
    _answering = false;
    notifyListeners();
  }

  int get totalQuestions => questions.length;
}
