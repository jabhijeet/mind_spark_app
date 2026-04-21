import 'package:flutter_test/flutter_test.dart';
import 'package:mind_spark_app/models/category.dart';
import 'package:mind_spark_app/models/difficulty.dart';
import 'package:mind_spark_app/models/question.dart';

void main() {
  group('Question', () {
    test('constructor and properties', () {
      const question = Question(
        id: 'q1',
        text: 'Sample question',
        options: ['A', 'B', 'C', 'D'],
        correctIndex: 0,
        difficulty: Difficulty.medium,
        category: Category.patterns,
      );

      expect(question.id, 'q1');
      expect(question.text, 'Sample question');
      expect(question.options, ['A', 'B', 'C', 'D']);
      expect(question.correctIndex, 0);
      expect(question.difficulty, Difficulty.medium);
      expect(question.category, Category.patterns);
    });

    test('fromJson creates Question correctly', () {
      final json = {
        'id': 'q2',
        'text': 'What is 2+2?',
        'options': ['3', '4', '5', '6'],
        'correctIndex': 1,
        'difficulty': 'easy',
        'category': 'sequences',
      };

      final question = Question.fromJson(json);

      expect(question.id, 'q2');
      expect(question.text, 'What is 2+2?');
      expect(question.options, ['3', '4', '5', '6']);
      expect(question.correctIndex, 1);
      expect(question.difficulty, Difficulty.easy);
      expect(question.category, Category.sequences);
    });

    test('toJson returns correct map', () {
      const question = Question(
        id: 'q3',
        text: 'Test',
        options: ['X', 'Y'],
        correctIndex: 1,
        difficulty: Difficulty.hard,
        category: Category.patterns,
      );

      final json = question.toJson();

      expect(json['id'], 'q3');
      expect(json['text'], 'Test');
      expect(json['options'], ['X', 'Y']);
      expect(json['correctIndex'], 1);
      expect(json['difficulty'], 'hard');
      expect(json['category'], 'patterns');
    });

    test('default difficulty is medium', () {
      const question = Question(
        id: 'q4',
        text: 'No difficulty specified',
        options: ['A', 'B'],
        correctIndex: 0,
      );
      expect(question.difficulty, Difficulty.medium);
    });
  });

  group('DifficultyExtension', () {
    test('label returns correct string', () {
      expect(Difficulty.easy.label, 'Easy');
      expect(Difficulty.medium.label, 'Medium');
      expect(Difficulty.hard.label, 'Hard');
    });

    test('points returns correct values', () {
      expect(Difficulty.easy.points, 1);
      expect(Difficulty.medium.points, 3);
      expect(Difficulty.hard.points, 5);
    });
  });
}