import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/difficulty.dart';
import '../providers/quiz_provider.dart';
import '../providers/voice_provider.dart';
import '../widgets/media_display_widget.dart';

class QuizScreen extends StatelessWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final voice = context.watch<VoiceProvider>();
    final totalQuestions = quiz.totalQuestions;
    final currentIndex = quiz.currentIndex.clamp(0, totalQuestions > 0 ? totalQuestions - 1 : 0);
    final question = totalQuestions > 0 ? quiz.questions[currentIndex] : null;
    final progress = totalQuestions > 0 ? (currentIndex + 1) / totalQuestions : 0.0;
    final colorScheme = Theme.of(context).colorScheme;

    if (question == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    // Start the timer if the quiz is timed and timer isn't already running
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (quiz.isTimed && !quiz.isTimerRunning && quiz.remainingTime != null && quiz.remainingTime! > 0) {
        quiz.startTimer();
      }
    });

    Future<bool> onWillPop(BuildContext currentContext) async {
      if (quiz.isFinished) return true;
      final shouldExit = await showDialog<bool>(
        context: currentContext,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pause & Exit Quiz?'),
          content: const Text(
            'Your quiz will be paused and saved. You can resume later from the home screen.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Continue Quiz'),
            ),
            TextButton(
              onPressed: () {
                quiz.pauseQuiz();
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(
                'Save & Exit',
                style: TextStyle(color: colorScheme.error),
              ),
            ),
          ],
        ),
      );
      return shouldExit ?? false;
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        final currentContext = context;
        final navigator = Navigator.of(currentContext);
        if (!didPop && !quiz.isFinished) {
          final shouldExit = await onWillPop(currentContext);
          if (shouldExit) {
            navigator.pop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Question ${currentIndex + 1} of $totalQuestions'),
          actions: [
            IconButton(
              icon: const Icon(Icons.grid_view),
              onPressed: () => _showQuestionGrid(context, quiz),
              tooltip: 'View all questions',
            ),
            // Voice toggle button
            IconButton(
              icon: Icon(
                voice.isVoiceEnabled
                    ? Icons.mic
                    : Icons.mic_off,
                color: voice.isVoiceEnabled
                    ? const Color(0xFF4CAF50)
                    : colorScheme.onSurface.withValues(alpha: 0.4),
              ),
              onPressed: () async {
                await voice.toggleVoiceMode();
                if (voice.isVoiceEnabled && voice.isVoiceAvailable) {
                  await voice.speakQuestion(question.text, question.options);
                }
              },
              tooltip: voice.isVoiceEnabled
                  ? 'Voice mode enabled (tap to disable)'
                  : 'Enable voice mode',
            ),
            
            // Voice listening button (only shown when voice is enabled)
            if (voice.isVoiceEnabled && voice.isVoiceAvailable)
              IconButton(
                icon: Icon(
                  voice.isListening
                      ? Icons.stop_circle
                      : Icons.mic_none,
                  color: voice.isListening
                      ? colorScheme.error
                      : colorScheme.primary,
                ),
                onPressed: () async {
                  await voice.toggleListening(
                    onResult: (text) {
                      // Result is handled in the voice provider
                    },
                    onAnswerSelected: (selectedIndex) {
                      quiz.answer(selectedIndex, context: context);
                    },
                    options: question.options,
                  );
                },
                tooltip: voice.isListening
                    ? 'Stop listening'
                    : 'Start voice answer',
              ),
            
            if (!quiz.isFinished)
              IconButton(
                icon: Icon(quiz.isPaused ? Icons.play_arrow : Icons.pause),
                onPressed: () {
                  if (quiz.isPaused) {
                    quiz.resumeQuiz();
                  } else {
                    quiz.pauseQuiz();
                  }
                },
                tooltip: quiz.isPaused ? 'Resume Quiz' : 'Pause Quiz',
              ),
            if (quiz.isTimed && quiz.remainingTime != null)
              Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: Chip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.timer, size: 16, color: colorScheme.error),
                      const SizedBox(width: 4),
                      Text(
                        '${quiz.remainingMinutes}m',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.error,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        quiz.formattedRemainingTime,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                  backgroundColor: colorScheme.error.withValues(alpha: 0.1),
                  side: BorderSide(color: colorScheme.error.withValues(alpha: 0.3)),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Chip(
                label: Text(
                  question.difficulty.label,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                backgroundColor: _getDifficultyColor(question.difficulty, colorScheme),
                side: BorderSide.none,
              ),
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(
                value: progress,
                backgroundColor: colorScheme.onSurface.withValues(alpha: 0.1),
                color: colorScheme.primary,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              
              // Voice status indicator
              if (voice.isVoiceEnabled && voice.isVoiceAvailable)
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: voice.isListening
                        ? colorScheme.primary.withValues(alpha: 0.1)
                        : voice.isSpeaking
                            ? Colors.amber.withValues(alpha: 0.1)
                            : const Color(0xFF4CAF50).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: voice.isListening
                          ? colorScheme.primary.withValues(alpha: 0.3)
                          : voice.isSpeaking
                              ? Colors.amber.withValues(alpha: 0.3)
                              : const Color(0xFF4CAF50).withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        voice.isListening
                            ? Icons.mic
                            : voice.isSpeaking
                                ? Icons.volume_up
                                : Icons.check_circle,
                        size: 16,
                        color: voice.isListening
                            ? colorScheme.primary
                            : voice.isSpeaking
                                ? Colors.amber
                                : const Color(0xFF4CAF50),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        voice.statusMessage,
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (voice.lastRecognizedText.isNotEmpty)
                        Expanded(
                          child: Text(
                            ' "${voice.lastRecognizedText}"',
                            style: TextStyle(
                              fontSize: 12,
                              color: colorScheme.onSurface.withValues(alpha: 0.4),
                              fontStyle: FontStyle.italic,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),
                ),
              
              // Timer display (prominent)
              if (quiz.isTimed && quiz.remainingTime != null && quiz.remainingTime! > 0)
                Container(
                  margin: const EdgeInsets.only(top: 16, bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.withValues(alpha: 0.3), width: 2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Time Remaining',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface.withValues(alpha: 0.7),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            quiz.formattedTimeWithMinutes,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        Icons.timer,
                        size: 32,
                        color: Colors.orange.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                ),
              
              const SizedBox(height: 24),
              Text(
                'Question ${currentIndex + 1}',
                style: TextStyle(
                  fontSize: 16,
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              
              // Scrollable question + options area inside AnimatedSwitcher
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.05, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: ListView(
                    key: ValueKey<int>(currentIndex),
                    children: [
                      Card(
                        elevation: 2,
                        margin: const EdgeInsets.only(bottom: 24),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        color: Theme.of(context).cardTheme.color ?? colorScheme.surfaceContainerHighest,
                        child: Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              MediaDisplayWidget(question: question),
                              Text(
                                question.text,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      ...List.generate(question.options.length, (index) {
                        final isSelected = quiz.answers[question.id] == index;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Card(
                            elevation: isSelected ? 4 : 1,
                            color: isSelected
                                ? colorScheme.primaryContainer
                                : colorScheme.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                color: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.onSurface.withValues(alpha: 0.15),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 12,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: isSelected
                                    ? colorScheme.primary
                                    : colorScheme.onSurface.withValues(alpha: 0.1),
                                child: Text(
                                  String.fromCharCode(65 + index),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: isSelected
                                        ? colorScheme.onPrimary
                                        : colorScheme.onSurface.withValues(alpha: 0.7),
                                  ),
                                ),
                              ),
                              title: Text(
                                question.options[index],
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected
                                      ? colorScheme.primary
                                      : colorScheme.onSurface,
                                ),
                              ),
                              trailing: isSelected
                                  ? Icon(
                                      Icons.check_circle,
                                      color: colorScheme.primary,
                                    )
                                  : null,
                              onTap: () => quiz.answer(index, context: context),
                            ),
                          ),
                        );
                      }),
                      
                      if (quiz.answers.containsKey(question.id))
                        Padding(
                          padding: const EdgeInsets.only(top: 16.0),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => quiz.clearAnswer(question.id),
                              icon: Icon(Icons.clear, color: colorScheme.error),
                              label: Text('Reset Answer', style: TextStyle(color: colorScheme.error)),
                            ),
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 16.0, bottom: 24.0),
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () {
                              _attemptSubmit(context, quiz);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: colorScheme.secondary,
                              foregroundColor: colorScheme.onSecondary,
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              (currentIndex == totalQuestions - 1) ? 'Submit Quiz' : 'Finish Early',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _attemptSubmit(BuildContext context, QuizProvider quiz, {bool fromGrid = false}) {
    final answeredCount = quiz.answers.length;
    final totalCount = quiz.totalQuestions;
    final unansweredCount = totalCount - answeredCount;

    if (unansweredCount > 0) {
      if (!fromGrid) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You have answered $answeredCount/$totalCount. Please review the $unansweredCount remaining questions.')),
        );
        _showQuestionGrid(context, quiz);
      } else {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Finish Early?'),
            content: Text('You have answered $answeredCount out of $totalCount questions.\n\n$unansweredCount questions are still unanswered. Are you sure you want to finish early?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              TextButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.pop(context); // Close the grid bottom sheet
                  quiz.submitQuiz();
                  Navigator.of(context).pushReplacementNamed('/result');
                },
                child: const Text('Submit Anyway', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      }
    } else {
      if (fromGrid) {
        Navigator.pop(context);
      }
      quiz.submitQuiz();
      Navigator.of(context).pushReplacementNamed('/result');
    }
  }

  Color _getDifficultyColor(Difficulty difficulty, ColorScheme colorScheme) {
    switch (difficulty) {
      case Difficulty.easy:
        return const Color(0xFF4CAF50).withValues(alpha: 0.2);
      case Difficulty.medium:
        return Colors.orange.withValues(alpha: 0.2);
      case Difficulty.hard:
        return colorScheme.error.withValues(alpha: 0.2);
    }
  }

  void _showQuestionGrid(BuildContext context, QuizProvider quiz) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext sheetContext) {
        final colorScheme = Theme.of(sheetContext).colorScheme;
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.5,
          maxChildSize: 0.8,
          builder: (_, controller) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Questions Overview',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            'Answered: ${quiz.answers.length}  |  Unanswered: ${quiz.totalQuestions - quiz.answers.length}',
                            style: TextStyle(
                              fontSize: 14,
                              color: colorScheme.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(sheetContext),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    controller: controller,
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: quiz.totalQuestions,
                    itemBuilder: (context, index) {
                      final qId = quiz.questions[index].id;
                      final hasAnswered = quiz.answers.containsKey(qId);
                      final isCurrent = index == quiz.currentIndex;
                      return InkWell(
                        onTap: () {
                          quiz.jumpToQuestion(index);
                          Navigator.pop(sheetContext);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: isCurrent
                                ? colorScheme.primary
                                : hasAnswered
                                    ? colorScheme.secondaryContainer
                                    : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            border: isCurrent
                                ? Border.all(color: colorScheme.onPrimary, width: 2)
                                : (!hasAnswered)
                                    ? Border.all(color: colorScheme.onSurface.withValues(alpha: 0.3), width: 1.5)
                                    : null,
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isCurrent
                                    ? colorScheme.onPrimary
                                    : hasAnswered
                                        ? colorScheme.onSecondaryContainer
                                        : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _attemptSubmit(context, quiz, fromGrid: true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.secondary,
                        foregroundColor: colorScheme.onSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Submit Quiz', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
