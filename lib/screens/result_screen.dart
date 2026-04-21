import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:share_plus/share_plus.dart';
import '../models/difficulty.dart';
import '../models/question.dart';
import '../models/user_info.dart';
import '../models/llm_config.dart';
import '../providers/quiz_provider.dart';
import '../providers/gamification_provider.dart';
import '../providers/analytics_provider.dart';
import '../providers/social_comparison_provider.dart';
import '../services/quiz_storage.dart';
import '../services/email_service.dart';
import '../services/gamification_service.dart';
import '../services/llm_config_service.dart';
import '../services/report_generation_service.dart';
import '../services/irt_scoring_service.dart';
import '../widgets/stat_cards.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  late ConfettiController _confettiController;
  bool _hasProcessedResults = false;
  Map<String, dynamic>? _iqReport;
  bool _isReportLoading = true;
  QuizResultUpdate? _recentRewards;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _generateReport(QuizProvider quiz) async {
    final responses = quiz.evaluationResults.values.map((r) => IRTResponse(
      difficulty: r.questionDifficulty.name,
      correct: r.correct,
      category: r.category?.name,
      responseTime: null,
    )).toList();

    final report = await ReportGenerationService.generateReport(
      userInfo: quiz.userInfo ?? UserInfo(name: 'User', questionCount: quiz.questions.length),
      responses: responses,
      totalTime: quiz.totalTimeTakenSeconds,
    );

    if (mounted) {
      setState(() {
        _iqReport = ReportGenerationService.formatForDisplay(report);
        _isReportLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final gamification = context.watch<GamificationProvider>();
    final score = quiz.score;
    final total = quiz.questions.length;
    final percentage = total > 0 ? (score / total * 100).round() : 0;
    final isPerfectScore = score == total && total > 0;
    final colorScheme = Theme.of(context).colorScheme;
    final timeTaken = quiz.totalTimeTakenSeconds;

    if (!_hasProcessedResults) {
      _hasProcessedResults = true;
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;

        final analytics = Provider.of<AnalyticsProvider>(context, listen: false);
        final socialComparison = Provider.of<SocialComparisonProvider>(context, listen: false);

        QuizStorage.saveLastResult(score, total);
        if (quiz.iqScore == null && total > 0) {
          quiz.calculateIQScore();
        }
        
        _generateReport(quiz);

        if (isPerfectScore || percentage >= 90) {
          _confettiController.play();
        }

        if (total > 0) {
          try {
            final result = await gamification.updateAfterQuizCompletion(
              score: score,
              totalQuestions: total,
              timeTakenSeconds: timeTaken,
              difficulty: quiz.selectedDifficulty?.name,
              category: null,
              isPerfectScore: isPerfectScore,
            );

            if (result.hasNewRewards && context.mounted) {
              _showRewardsNotification(context, result);
            }

            if (result.streakExtended && context.mounted) {
              _showStreakNotification(context, result.currentStreak);
            }
          } catch (e) {
            debugPrint('Failed to update gamification: $e');
          }

          try {
            final categories = quiz.questions
                .map((q) => q.category)
                .where((c) => c != null)
                .map((c) => c!.name)
                .toSet()
                .toList();
            final difficultyBreakdown = _calculateDifficultyBreakdown(quiz.questions);

            await analytics.recordSessionFromQuiz(
              totalQuestions: total,
              correctAnswers: score,
              timeSpentSeconds: timeTaken,
              categories: categories,
              difficultyBreakdown: difficultyBreakdown,
            );
          } catch (e) {
            debugPrint('Failed to record analytics: $e');
          }

          try {
            final avgTimePerQuestion = total > 0 ? timeTaken / total.toDouble() : 0.0;
            await socialComparison.submitScore(
              score: score.toDouble(),
              iqScore: quiz.iqScore ?? 100,
              difficulty: quiz.selectedDifficulty?.name ?? 'Easy',
              totalQuestions: total,
              correctAnswers: score,
              timePerQuestion: avgTimePerQuestion,
            );

            final stats = await socialComparison.getStatistics();
            final averageScore = stats.averageScore;
            if (percentage > averageScore && mounted) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('🎯 Your score is better than average (${averageScore.round()}%)!'),
                      backgroundColor: const Color(0xFF4CAF50),
                      duration: const Duration(seconds: 3),
                    ),
                  );
                }
              });
            }
          } catch (e) {
            debugPrint('Failed to submit to social comparison: $e');
          }
        }
      });
    }

    Color getScoreColor() {
      if (percentage >= 90) return colorScheme.secondary;
      if (percentage >= 70) return colorScheme.primary;
      if (percentage >= 50) return colorScheme.tertiary;
      return colorScheme.error;
    }

    String getPerformanceMessage() {
      if (percentage >= 90) return 'Outstanding!';
      if (percentage >= 70) return 'Great job!';
      if (percentage >= 50) return 'Good effort!';
      return 'Keep practicing!';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Results'),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (_recentRewards != null && (_recentRewards!.newAchievements.isNotEmpty || _recentRewards!.newBadges.isNotEmpty))
                  Container(
                    margin: const EdgeInsets.only(bottom: 24),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF50).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF4CAF50).withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.stars, color: Color(0xFF4CAF50), size: 32),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            (() {
                              final ach = _recentRewards!.newAchievements.length;
                              final bdg = _recentRewards!.newBadges.length;
                              if (ach > 0 && bdg > 0) return 'Earned $ach achievement${ach > 1 ? 's' : ''} and $bdg badge${bdg > 1 ? 's' : ''}!';
                              if (ach > 0) return 'Earned $ach achievement${ach > 1 ? 's' : ''}!';
                              return 'Earned $bdg badge${bdg > 1 ? 's' : ''}!';
                            })(),
                            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4CAF50)),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF4CAF50)),
                          onPressed: () {
                            setState(() {
                              _recentRewards = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 200,
                      height: 200,
                      child: CircularProgressIndicator(
                        value: percentage / 100,
                        strokeWidth: 12,
                        backgroundColor: colorScheme.onSurface.withValues(alpha: 0.1),
                        color: getScoreColor(),
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          '$score / $total',
                          style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '$percentage%',
                          style: TextStyle(fontSize: 24, color: getScoreColor(), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                Text(
                  getPerformanceMessage(),
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Text(
                  'You answered $score out of $total questions correctly. (Attempted: ${quiz.answers.length})',
                  style: TextStyle(fontSize: 18, color: colorScheme.onSurface.withValues(alpha: 0.6)),
                  textAlign: TextAlign.center,
                ),

                if (timeTaken > 0) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Time: ${_formatTime(timeTaken)}',
                    style: TextStyle(
                      fontSize: 16,
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],

                if (quiz.iqScore != null && total > 0) ...[
                  const SizedBox(height: 24),
                  SelectionArea(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.2), width: 1),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'IQ Score',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: colorScheme.primary),
                              ),
                              const SizedBox(width: 8),
                              Tooltip(
                                message: 'Estimated IQ based on your performance, time taken, and question difficulty.',
                                margin: const EdgeInsets.symmetric(horizontal: 20),
                                child: Icon(Icons.info_outline, size: 16, color: colorScheme.primary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          SelectableText(
                            '${quiz.iqScore}',
                            style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: colorScheme.primary),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            quiz.getIQInterpretation(),
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: colorScheme.primary.withValues(alpha: 0.8)),
                          ),
                          const SizedBox(height: 12),
                          SelectableText(
                            quiz.getIQDescription(),
                            style: TextStyle(fontSize: 14, color: colorScheme.onSurface.withValues(alpha: 0.6)),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          _buildIQBarGraph(context, quiz.iqScore!, colorScheme),
                          const SizedBox(height: 8),
                          Text(
                            'Top ${(100 - quiz.getIQPercentile()).toStringAsFixed(1)}% of population',
                            style: TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: colorScheme.primary.withValues(alpha: 0.7)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                
                if (_isReportLoading)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: CircularProgressIndicator(),
                  )
                else if (_iqReport != null)
                  _buildDetailedIQReport(colorScheme),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pushNamed('/answer-review');
                    },
                    icon: const Icon(Icons.rate_review_outlined),
                    label: const Text('Review Answers', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colorScheme.primary, width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        final config = await LLMConfigService.getCurrentConfig();
                        await EmailService.sendResultsEmail(
                          userInfo: quiz.userInfo,
                          questions: quiz.questions,
                          answers: quiz.answers,
                          score: quiz.score,
                          iqScore: quiz.iqScore,
                          llmProvider: config.provider.name,
                          llmModel: config.model,
                          date: DateTime.now(),
                          recipients: [],
                          subject: 'Mind Spark App - Quiz Results',
                        );
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Email client opened with results.'), duration: Duration(seconds: 2)),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to send email: $e'), backgroundColor: colorScheme.error, duration: const Duration(seconds: 3)),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.email_outlined),
                    label: const Text('Send Results via Email', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4CAF50),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      if (!mounted) return;
                      final socialComparison = Provider.of<SocialComparisonProvider>(context, listen: false);
                      try {
                        final config = await LLMConfigService.getCurrentConfig();
                        final avgTimePerQuestion = total > 0 ? timeTaken / total.toDouble() : 0.0;
                        
                        await socialComparison.submitScore(
                          score: score.toDouble(),
                          iqScore: quiz.iqScore ?? 100,
                          difficulty: quiz.selectedDifficulty?.name ?? 'Easy',
                          totalQuestions: total,
                          correctAnswers: score,
                          timePerQuestion: avgTimePerQuestion,
                        );
                        
                        final shareText = _composeShareText(quiz, config, _iqReport);
                        await SharePlus.instance.share(
                          ShareParams(
                            text: shareText,
                            title: 'My Mind Spark Results',
                          ),
                        );
                        
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Score shared anonymously!'), backgroundColor: Color(0xFF4CAF50), duration: Duration(seconds: 2)),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to share score: $e'), backgroundColor: colorScheme.error, duration: const Duration(seconds: 3)),
                          );
                        }
                      }
                    },
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Share', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: colorScheme.secondary, width: 2),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          quiz.reset();
                          Navigator.of(context).pushNamedAndRemoveUntil('/home', (route) => false);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.primary,
                          foregroundColor: colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Back to Home', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),

                // Gamification Stats
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colorScheme.secondary.withValues(alpha: 0.2), width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.emoji_events, color: colorScheme.tertiary),
                          const SizedBox(width: 8),
                          Row(
                            children: [
                              Text(
                                'Progress & Achievements',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: colorScheme.onSurface),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: Icon(Icons.info_outline, size: 20, color: colorScheme.primary),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text('Progress & Achievements'),
                                      content: const Text(
                                          '• Day Streak: Number of consecutive days you have taken a quiz.\n\n'
                                          '• Points: Total score accumulated across all your quizzes.\n\n'
                                          '• Quizzes: Total number of quizzes you have completed.'
                                      ),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))
                                      ],
                                    )
                                  );
                                },
                              ),
                            ],
                          ),
                          const Spacer(),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pushNamed('/achievements');
                            },
                            child: const Text('View All'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          StatCircleItem(
                            icon: Icons.local_fire_department,
                            value: '${gamification.streak.currentStreak}',
                            label: 'Day Streak',
                            color: colorScheme.error,
                            valueFontSize: 20,
                          ),
                          StatCircleItem(
                            icon: Icons.star,
                            value: '${gamification.totalPoints}',
                            label: 'Points',
                            color: colorScheme.primary,
                            valueFontSize: 20,
                          ),
                          StatCircleItem(
                            icon: Icons.check_circle,
                            value: '${gamification.totalQuizzesCompleted}',
                            label: 'Quizzes',
                            color: colorScheme.secondary,
                            valueFontSize: 20,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (gamification.achievementsWithProgress.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Achievements: ${gamification.achievementsWithProgress.where((a) => a.isCompleted).length}/${gamification.achievementsWithProgress.length}',
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 8),
                            LinearProgressIndicator(
                              value: gamification.overallCompletionPercentage,
                              backgroundColor: colorScheme.onSurface.withValues(alpha: 0.1),
                              color: colorScheme.tertiary,
                              minHeight: 8,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        ),
                      const SizedBox(height: 8),
                      if (gamification.getNextAchievement != null)
                        Text(
                          'Next: ${gamification.getNextAchievement!.achievement.title}',
                          style: TextStyle(fontSize: 13, color: colorScheme.onSurface.withValues(alpha: 0.5), fontStyle: FontStyle.italic),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: [
                colorScheme.primary,
                colorScheme.secondary,
                colorScheme.tertiary,
                colorScheme.error,
                colorScheme.secondaryContainer,
              ],
              numberOfParticles: 30,
              gravity: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedIQReport(ColorScheme colorScheme) {
    if (_iqReport == null) return const SizedBox.shrink();

    final cp = _iqReport!['cognitive_profile'] as Map<String, dynamic>?;
    final strengths = (cp?['strengths'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final weaknesses = (cp?['weaknesses'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final recommendations = (_iqReport!['recommendations'] as List?)?.map((e) => e.toString()).toList() ?? [];

    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics_outlined, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Current Test Performance Analysis',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (strengths.isNotEmpty) ...[
            Text('Strengths', style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: strengths.map((s) => Chip(
                label: Text(s),
                backgroundColor: Colors.green.withValues(alpha: 0.2),
                side: BorderSide.none,
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],

          if (weaknesses.isNotEmpty) ...[
            Text('Areas to Improve', style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: weaknesses.map((w) => Chip(
                label: Text(w),
                backgroundColor: Colors.orange.withValues(alpha: 0.2),
                side: BorderSide.none,
              )).toList(),
            ),
            const SizedBox(height: 16),
          ],

          if (recommendations.isNotEmpty) ...[
            Text('Recommendations', style: TextStyle(fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
            const SizedBox(height: 8),
            ...recommendations.map((r) => Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• ', style: TextStyle(fontSize: 16, color: colorScheme.primary)),
                  Expanded(child: Text(r, style: TextStyle(color: colorScheme.onSurfaceVariant))),
                ],
              ),
            )),
          ],
        ],
      ),
    );
  }

  String _composeShareText(QuizProvider quiz, LLMConfig config, Map<String, dynamic>? report) {
    final buffer = StringBuffer();
    buffer.writeln('My Mind Spark Results 🧠');
    buffer.writeln('Date: ${DateTime.now().toLocal().toString().split('.')[0]}');
    buffer.writeln('Score: ${quiz.score} / ${quiz.questions.length}');
    if (quiz.iqScore != null) {
      buffer.writeln('IQ Range Estimate: ${quiz.iqScore}');
      buffer.writeln('(${quiz.getIQInterpretation()})');
    }

    if (report != null) {
      final cp = report['cognitive_profile'] as Map<String, dynamic>?;
      if (cp != null && cp['strengths'] != null && cp['strengths'].isNotEmpty) {
         buffer.writeln('Strengths: ${(cp['strengths'] as List).join(', ')}');
      }
    }

    // Attach basic LLM configuration to share for authenticity
    buffer.writeln('Provider: ${config.provider.name} | Model: ${config.model}');
    
    buffer.writeln('\nDetailed Answers:');
    for (var i = 0; i < quiz.questions.length; i++) {
       final q = quiz.questions[i];
       final isCorrect = quiz.answers.containsKey(q.id) && quiz.answers[q.id] == q.correctIndex;
       buffer.writeln('Q${i+1}: ${q.text}');
       buffer.writeln(isCorrect ? '✅ Correct' : '❌ Incorrect');
       if (q.explanation != null && q.explanation!.isNotEmpty) {
          buffer.writeln('Explanation: ${q.explanation}');
       }
       buffer.writeln('--');
    }
    buffer.writeln('Take the test yourself on Mind Spark App!');
    return buffer.toString();
  }

  String _formatTime(int seconds) {
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}m ${secs}s';
  }

  void _showRewardsNotification(BuildContext context, QuizResultUpdate result) {
    if (mounted) {
      setState(() {
        _recentRewards = result;
      });
    }
  }

  void _showStreakNotification(BuildContext context, int streakDays) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🔥 Streak extended to $streakDays day${streakDays > 1 ? 's' : ''}!'),
            backgroundColor: Colors.deepOrange,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    });
  }

  Map<Difficulty, int> _calculateDifficultyBreakdown(List<Question> questions) {
    final breakdown = <Difficulty, int>{};
    for (final question in questions) {
      breakdown.update(
        question.difficulty,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }
    return breakdown;
  }

  Widget _buildIQBarGraph(BuildContext context, int iqScore, ColorScheme colorScheme) {
    const double minIq = 40.0;
    const double maxIq = 160.0;
    final double normalized = ((iqScore - minIq) / (maxIq - minIq)).clamp(0.0, 1.0);

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  height: 12,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    gradient: const LinearGradient(
                      colors: [
                        Colors.red,
                        Colors.orange,
                        Colors.yellow,
                        Colors.lightGreen,
                        Colors.green,
                      ],
                      stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  left: (constraints.maxWidth * normalized) - 12,
                  top: -10,
                  child: Icon(
                    Icons.arrow_drop_down,
                    size: 32,
                    color: colorScheme.onSurface,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('40', style: TextStyle(fontSize: 12, color: colorScheme.onSurface.withValues(alpha: 0.6))),
            Text('100', style: TextStyle(fontSize: 12, color: colorScheme.onSurface.withValues(alpha: 0.6))),
            Text('160', style: TextStyle(fontSize: 12, color: colorScheme.onSurface.withValues(alpha: 0.6))),
          ],
        ),
      ],
    );
  }
}