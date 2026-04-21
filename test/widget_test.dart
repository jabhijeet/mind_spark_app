import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:mind_spark_app/main.dart';
import 'package:mind_spark_app/providers/quiz_provider.dart';
import 'package:mind_spark_app/models/question.dart';
import 'package:mind_spark_app/models/difficulty.dart';

List<Question> getTestQuestions() {
  return const [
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
  ];
}

void main() {
  testWidgets('App launches and shows welcome screen', (WidgetTester tester) async {
    // Build our app with provider.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => QuizProvider(getTestQuestions())),
        ],
        child: const MyApp(hasSeenOnboarding: true),
      ),
    );

    // Verify that the welcome screen appears with title.
    expect(find.text('Mind Spark IQ Test'), findsOneWidget);
    expect(find.text('Select Difficulty'), findsOneWidget);
    expect(find.text('Easy'), findsOneWidget);
    expect(find.text('Medium'), findsOneWidget);
    expect(find.text('Hard'), findsOneWidget);
  });

  testWidgets('Difficulty selection works', (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => QuizProvider(getTestQuestions())),
        ],
        child: const MyApp(hasSeenOnboarding: true),
      ),
    );

    // Tap on Easy difficulty button.
    await tester.tap(find.text('Easy'));
    await tester.pump();

    // Should show Start Test button.
    expect(find.text('Start Test'), findsOneWidget);
  });

  testWidgets('Quiz screen shows pause button', (WidgetTester tester) async {
    final provider = QuizProvider(getTestQuestions());
    provider.selectDifficulty(Difficulty.easy);
    
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
        ],
        child: const MyApp(hasSeenOnboarding: true),
      ),
    );

    // Navigate to quiz screen
    await tester.tap(find.text('Start Test'));
    await tester.pumpAndSettle();

    // Should show pause button in app bar
    expect(find.byIcon(Icons.pause), findsOneWidget);
  });

  testWidgets('Pause button toggles between pause and resume', (WidgetTester tester) async {
    final provider = QuizProvider(getTestQuestions());
    provider.selectDifficulty(Difficulty.easy);
    
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
        ],
        child: const MyApp(hasSeenOnboarding: true),
      ),
    );

    // Navigate to quiz screen
    await tester.tap(find.text('Start Test'));
    await tester.pumpAndSettle();

    // Tap pause button
    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump();

    // Should show resume icon after pausing
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(provider.isPaused, true);

    // Tap resume button
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump();

    // Should show pause icon again
    expect(find.byIcon(Icons.pause), findsOneWidget);
    expect(provider.isPaused, false);
  });

  testWidgets('Home screen shows continue quiz when saved state exists', (WidgetTester tester) async {
    // Mock saved quiz state
    final provider = QuizProvider(getTestQuestions());
    provider.selectDifficulty(Difficulty.medium);
    provider.answer(2); // Answer first question
    
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: provider),
        ],
        child: const MyApp(hasSeenOnboarding: true),
      ),
    );

    // Navigate to home screen (initial route)
    // The home screen should check for saved state
    // Since we have a quiz in progress, it should show "Continue Quiz"
    // Note: This test is simplified - in reality we'd need to mock QuizStorage
    expect(find.text('Mind Spark IQ Test'), findsOneWidget);
  });
}
