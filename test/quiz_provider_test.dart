import 'package:flutter_test/flutter_test.dart';
import 'package:mind_spark_app/models/difficulty.dart';
import 'package:mind_spark_app/models/question.dart';
import 'package:mind_spark_app/providers/quiz_provider.dart';

void main() {
  group('QuizProvider', () {
    late List<Question> sampleQuestions;

    setUp(() {
      sampleQuestions = const [
        Question(
          id: 'q1',
          text: 'What is 2 + 2?',
          options: ['1', '3', '4', '5'],
          correctIndex: 2,
          difficulty: Difficulty.easy,
        ),
        Question(
          id: 'q2',
          text: 'Capital of France?',
          options: ['Paris', 'London', 'Berlin', 'Madrid'],
          correctIndex: 0,
          difficulty: Difficulty.medium,
        ),
        Question(
          id: 'q3',
          text: 'Hard question',
          options: ['A', 'B', 'C', 'D'],
          correctIndex: 1,
          difficulty: Difficulty.hard,
        ),
      ];
    });

    test('initial state', () {
      final provider = QuizProvider(sampleQuestions);
      expect(provider.currentIndex, 0);
      expect(provider.score, 0);
      expect(provider.answers.isEmpty, true);
      expect(provider.isFinished, false);
      expect(provider.selectedDifficulty, null);
      expect(provider.questions.length, 3);
    });

    test('answer updates score and index', () {
      final provider = QuizProvider(sampleQuestions);
      provider.answer(2); // correct answer for first question
      expect(provider.score, 1);
      expect(provider.currentIndex, 1);
      expect(provider.answers['q1'], 2);
    });

    test('answer with wrong answer does not increase score', () {
      final provider = QuizProvider(sampleQuestions);
      provider.answer(0); // wrong answer
      expect(provider.score, 0);
      expect(provider.currentIndex, 1);
    });

    test('isFinished becomes true after answering all questions', () {
      final provider = QuizProvider(sampleQuestions);
      provider.answer(2);
      provider.answer(0);
      provider.answer(1);
      expect(provider.isFinished, true);
      expect(provider.currentIndex, 3);
    });

    test('reset returns to initial state', () {
      final provider = QuizProvider(sampleQuestions);
      provider.answer(2);
      provider.answer(0);
      provider.reset();
      expect(provider.currentIndex, 0);
      expect(provider.score, 0);
      expect(provider.answers.isEmpty, true);
    });

    test('selectDifficulty filters questions', () {
      final provider = QuizProvider(sampleQuestions);
      provider.selectDifficulty(Difficulty.easy);
      expect(provider.selectedDifficulty, Difficulty.easy);
      expect(provider.questions.length, 1);
      expect(provider.questions.first.id, 'q1');
    });

    test('clearDifficulty resets filter', () {
      final provider = QuizProvider(sampleQuestions);
      provider.selectDifficulty(Difficulty.easy);
      provider.clearDifficulty();
      expect(provider.selectedDifficulty, null);
      expect(provider.questions.length, 3);
    });

    test('totalQuestions returns filtered count', () {
      final provider = QuizProvider(sampleQuestions);
      expect(provider.totalQuestions, 3);
      provider.selectDifficulty(Difficulty.medium);
      expect(provider.totalQuestions, 1);
    });

    test('calculateIQScore computes IQ for perfect score', () {
      final provider = QuizProvider(sampleQuestions);
      // Answer all questions correctly
      provider.answer(2); // q1 correct
      provider.answer(0); // q2 correct
      provider.answer(1); // q3 correct
      
      provider.calculateIQScore();
      expect(provider.iqScore, isNotNull);
      expect(provider.iqScore, greaterThan(100)); // Perfect score should be > 100
      expect(provider.getIQInterpretation(), isNotEmpty);
      expect(provider.getIQDescription(), isNotEmpty);
      expect(provider.getIQPercentile(), greaterThan(50.0));
    });

    test('calculateIQScore returns null for empty questions', () {
      final provider = QuizProvider([]);
      provider.calculateIQScore();
      expect(provider.iqScore, isNull);
    });

    test('reset clears IQ score', () {
      final provider = QuizProvider(sampleQuestions);
      provider.answer(2); // q1 correct
      provider.answer(0); // q2 correct
      provider.calculateIQScore();
      expect(provider.iqScore, isNotNull);
      
      provider.reset();
      expect(provider.iqScore, isNull);
      expect(provider.score, 0);
      expect(provider.currentIndex, 0);
    });

    test('IQ interpretation methods return empty string when no IQ calculated', () {
      final provider = QuizProvider(sampleQuestions);
      expect(provider.getIQInterpretation(), '');
      expect(provider.getIQDescription(), '');
      expect(provider.getIQPercentile(), 0.0);
    });

    test('pauseQuiz sets isPaused to true and prevents answering', () {
      final provider = QuizProvider(sampleQuestions);
      expect(provider.isPaused, false);
      
      provider.pauseQuiz();
      expect(provider.isPaused, true);
      
      // Should not be able to answer while paused
      final initialScore = provider.score;
      final initialIndex = provider.currentIndex;
      provider.answer(2); // Try to answer correctly
      expect(provider.score, initialScore);
      expect(provider.currentIndex, initialIndex);
    });

    test('resumeQuiz sets isPaused to false and allows answering', () {
      final provider = QuizProvider(sampleQuestions);
      provider.pauseQuiz();
      expect(provider.isPaused, true);
      
      provider.resumeQuiz();
      expect(provider.isPaused, false);
      
      // Should be able to answer after resuming
      final initialScore = provider.score;
      provider.answer(2); // Correct answer
      expect(provider.score, initialScore + 1);
      expect(provider.currentIndex, 1);
    });

    test('pauseQuiz does nothing if already paused', () {
      final provider = QuizProvider(sampleQuestions);
      provider.pauseQuiz();
      expect(provider.isPaused, true);
      
      // Call pauseQuiz again
      provider.pauseQuiz();
      expect(provider.isPaused, true); // Should still be true
    });

    test('resumeQuiz does nothing if not paused', () {
      final provider = QuizProvider(sampleQuestions);
      expect(provider.isPaused, false);
      
      provider.resumeQuiz();
      expect(provider.isPaused, false); // Should still be false
    });

    test('reset clears pause state', () {
      final provider = QuizProvider(sampleQuestions);
      provider.pauseQuiz();
      expect(provider.isPaused, true);
      
      provider.reset();
      expect(provider.isPaused, false);
    });

    test('restoreFromSavedState loads saved quiz state', () {
      final provider = QuizProvider(sampleQuestions);
      // Simulate answering some questions
      provider.answer(2); // Correct answer for q1
      provider.answer(0); // Correct answer for q2
      
      // Create a valid state map matching what QuizStorage.saveQuizState would produce
      final state = {
        'questions': sampleQuestions.map((q) => q.toJson()).toList(),
        'currentIndex': 2, // After answering 2 questions
        'score': 2, // Both answers were correct
        'answers': {'q1': 2, 'q2': 0},
        'selectedDifficulty': null,
        'isTimed': false,
        'remainingTime': null,
        'totalTimeSeconds': null,
        'savedAt': DateTime.now().toIso8601String(),
      };
      
      // Verify restoreFromSavedState returns true (successful restoration)
      expect(provider.restoreFromSavedState(state), isTrue);
    });
  });
}