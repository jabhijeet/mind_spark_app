import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/quiz_provider.dart';
import '../widgets/media_display_widget.dart';

enum FilterType { all, correct, wrong, unanswered }

/// Screen for reviewing quiz answers after completion.
/// Shows each question with the user's answer and the correct answer.
class AnswerReviewScreen extends StatefulWidget {
  const AnswerReviewScreen({super.key});

  @override
  State<AnswerReviewScreen> createState() => _AnswerReviewScreenState();
}

class _AnswerReviewScreenState extends State<AnswerReviewScreen> {
  FilterType _filter = FilterType.all;

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final questions = quiz.questions;
    final answers = quiz.answers;
    final colorScheme = Theme.of(context).colorScheme;

    int correctCount = 0;
    int wrongCount = 0;
    int unansweredCount = 0;

    for (final q in questions) {
      final userAnswer = answers[q.id];
      final isCorrect = userAnswer == q.correctIndex;
      final wasSkipped = userAnswer == null || userAnswer == -1;
      
      if (wasSkipped) {
        unansweredCount++;
      } else if (isCorrect) {
        correctCount++;
      } else {
        wrongCount++;
      }
    }

    final filteredQuestions = questions.where((q) {
      final userAnswer = answers[q.id];
      final isCorrect = userAnswer == q.correctIndex;
      final wasSkipped = userAnswer == null || userAnswer == -1;
      
      if (_filter == FilterType.correct) return isCorrect && !wasSkipped;
      if (_filter == FilterType.wrong) return !isCorrect && !wasSkipped;
      if (_filter == FilterType.unanswered) return wasSkipped;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Answers'),
      ),
      body: Column(
        children: [
          // Summary header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.primaryContainer.withValues(alpha: 0.3),
              border: Border(
                bottom: BorderSide(
                  color: colorScheme.primary.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  context,
                  icon: Icons.check_circle,
                  value: '$correctCount',
                  label: 'Correct',
                  color: const Color(0xFF4CAF50),
                  filterType: FilterType.correct,
                ),
                _buildSummaryItem(
                  context,
                  icon: Icons.cancel,
                  value: '$wrongCount',
                  label: 'Wrong',
                  color: colorScheme.error,
                  filterType: FilterType.wrong,
                ),
                _buildSummaryItem(
                  context,
                  icon: Icons.skip_next,
                  value: '$unansweredCount',
                  label: 'Skipped',
                  color: Colors.orange,
                  filterType: FilterType.unanswered,
                ),
                _buildSummaryItem(
                  context,
                  icon: Icons.quiz,
                  value: '${questions.length}',
                  label: 'Total',
                  color: colorScheme.primary,
                  filterType: FilterType.all,
                ),
              ],
            ),
          ),

          // Questions list
          Expanded(
            child: SelectionArea(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
              itemCount: filteredQuestions.length,
              itemBuilder: (context, index) {
                final question = filteredQuestions[index];
                final originalIndex = questions.indexOf(question);
                final userAnswer = answers[question.id];
                final isCorrect = userAnswer == question.correctIndex;
                final wasSkipped = userAnswer == null || userAnswer == -1;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: wasSkipped
                          ? Colors.orange.withValues(alpha: 0.5)
                          : isCorrect
                              ? const Color(0xFF4CAF50).withValues(alpha: 0.5)
                              : colorScheme.error.withValues(alpha: 0.5),
                      width: 1.5,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Question header
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: wasSkipped
                                    ? Colors.orange.withValues(alpha: 0.1)
                                    : isCorrect
                                        ? const Color(0xFF4CAF50).withValues(alpha: 0.1)
                                        : colorScheme.error.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Icon(
                                  wasSkipped
                                      ? Icons.skip_next
                                      : isCorrect
                                          ? Icons.check
                                          : Icons.close,
                                  size: 18,
                                  color: wasSkipped
                                      ? Colors.orange
                                      : isCorrect
                                          ? const Color(0xFF4CAF50)
                                          : colorScheme.error,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Question ${originalIndex + 1}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: wasSkipped
                                    ? Colors.orange.withValues(alpha: 0.1)
                                    : isCorrect
                                        ? const Color(0xFF4CAF50).withValues(alpha: 0.1)
                                        : colorScheme.error.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                wasSkipped
                                    ? 'Skipped'
                                    : isCorrect
                                        ? 'Correct'
                                        : 'Wrong',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: wasSkipped
                                      ? Colors.orange
                                      : isCorrect
                                          ? const Color(0xFF4CAF50)
                                          : colorScheme.error,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        MediaDisplayWidget(question: question),

                        // Question text
                        Text(
                          question.text,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Options
                        ...List.generate(question.options.length, (optIndex) {
                          final isUserAnswer = userAnswer == optIndex;
                          final isCorrectAnswer =
                              optIndex == question.correctIndex;

                          Color? bgColor;
                          Color? borderColor;
                          IconData? trailingIcon;

                          if (isCorrectAnswer) {
                            bgColor = const Color(0xFF4CAF50).withValues(alpha: 0.1);
                            borderColor = const Color(0xFF4CAF50).withValues(alpha: 0.5);
                            trailingIcon = Icons.check_circle;
                          } else if (isUserAnswer && !isCorrect) {
                            bgColor = colorScheme.error.withValues(alpha: 0.1);
                            borderColor = colorScheme.error.withValues(alpha: 0.5);
                            trailingIcon = Icons.cancel;
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: bgColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: borderColor ??
                                    colorScheme.onSurface
                                        .withValues(alpha: 0.1),
                                width: borderColor != null ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 14,
                                  backgroundColor: isCorrectAnswer
                                      ? const Color(0xFF4CAF50)
                                      : isUserAnswer && !isCorrect
                                          ? colorScheme.error
                                          : colorScheme.onSurface
                                              .withValues(alpha: 0.1),
                                  child: Text(
                                    String.fromCharCode(65 + optIndex),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: (isCorrectAnswer ||
                                              (isUserAnswer && !isCorrect))
                                          ? Colors.white
                                          : colorScheme.onSurface
                                              .withValues(alpha: 0.6),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    question.options[optIndex],
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight:
                                          (isCorrectAnswer || isUserAnswer)
                                              ? FontWeight.w600
                                              : FontWeight.normal,
                                      color: colorScheme.onSurface,
                                    ),
                                  ),
                                ),
                                if (trailingIcon != null)
                                  Icon(
                                    trailingIcon,
                                    size: 20,
                                    color: isCorrectAnswer
                                        ? const Color(0xFF4CAF50)
                                        : colorScheme.error,
                                  ),
                              ],
                            ),
                          );
                        }),
                        if (question.explanation != null && question.explanation!.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: colorScheme.secondaryContainer.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.lightbulb_outline, size: 20, color: colorScheme.secondary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    question.explanation!,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: colorScheme.onSecondaryContainer,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
    required FilterType filterType,
  }) {
    final isSelected = _filter == filterType;
    return InkWell(
      onTap: () {
        setState(() {
          _filter = filterType;
        });
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.5) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
