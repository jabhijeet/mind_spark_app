import 'package:flutter/foundation.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:mind_spark_app/models/question.dart';
import 'package:mind_spark_app/models/user_info.dart';

class EmailService {
  /// Sends an email with quiz results.
  /// 
  /// [userInfo] optional user information (name, age, country)
  /// [questions] list of questions that were presented
  /// [answers] map of question ID to selected answer index
  /// [score] number of correct answers
  /// [iqScore] calculated IQ score (optional)
  /// [llmProvider] the LLM provider used
  /// [llmModel] the LLM model used
  /// [date] the date/time the quiz was taken
  /// [recipients] list of email addresses (optional, defaults to empty)
  /// [subject] email subject (optional)
  static Future<void> sendResultsEmail({
    UserInfo? userInfo,
    required List<Question> questions,
    required Map<String, int> answers,
    required int score,
    int? iqScore,
    String? llmProvider,
    String? llmModel,
    DateTime? date,
    List<String> recipients = const [],
    String subject = 'Mind Spark App - Quiz Results',
  }) async {
    final body = _composeEmailBody(
      userInfo: userInfo,
      questions: questions,
      answers: answers,
      score: score,
      iqScore: iqScore,
      llmProvider: llmProvider,
      llmModel: llmModel,
      date: date ?? DateTime.now(),
    );

    String? encodeQueryParameters(Map<String, String> params) {
      return params.entries
          .map((MapEntry<String, String> e) =>
              '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');
    }

    try {
      if (kIsWeb) {
        final Uri emailUri = Uri(
          scheme: 'mailto',
          path: recipients.join(','),
          query: encodeQueryParameters(<String, String>{
            'subject': subject,
            'body': body,
          }),
        );
        if (await canLaunchUrl(emailUri)) {
          await launchUrl(emailUri);
        } else {
          throw Exception('Could not launch email client on web.');
        }
      } else {
        final Email email = Email(
          body: body,
          subject: subject,
          recipients: recipients,
          isHTML: false,
        );
        await FlutterEmailSender.send(email);
      }
    } catch (e) {
      // If sending fails, rethrow with a more descriptive error
      throw Exception('Failed to send email: $e');
    }
  }

  /// Composes a plain‑text email body with all relevant details.
  static String _composeEmailBody({
    UserInfo? userInfo,
    required List<Question> questions,
    required Map<String, int> answers,
    required int score,
    int? iqScore,
    String? llmProvider,
    String? llmModel,
    DateTime? date,
  }) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln('Mind Spark App – Quiz Results');
    buffer.writeln('=' * 40);
    if (date != null) {
      buffer.writeln('Date: ${date.toLocal().toString().split('.')[0]}');
    }
    if (llmProvider != null) {
      buffer.writeln('AI Provider: $llmProvider');
      if (llmModel != null) buffer.writeln('AI Model: $llmModel');
    }
    buffer.writeln();

    // User information
    if (userInfo != null) {
      buffer.writeln('User Information:');
      if (userInfo.name != null) buffer.writeln('  Name: ${userInfo.name}');
      if (userInfo.age != null) buffer.writeln('  Age: ${userInfo.age}');
      if (userInfo.gender != null) buffer.writeln('  Gender: ${userInfo.gender}');
      if (userInfo.country != null) buffer.writeln('  Country: ${userInfo.country}');
      buffer.writeln('  Number of questions: ${userInfo.questionCount}');
      buffer.writeln();
    }

    // Summary
    buffer.writeln('Quiz Summary:');
    buffer.writeln('  Total questions: ${questions.length}');
    buffer.writeln('  Correct answers: $score');
    buffer.writeln('  Score: ${(questions.isNotEmpty ? (score / questions.length * 100).toStringAsFixed(1) : '0')}%');
    if (iqScore != null) {
      buffer.writeln('  IQ Score: $iqScore');
    }
    buffer.writeln();

    // Detailed question‑by‑question breakdown
    buffer.writeln('Detailed Answers:');
    buffer.writeln('=' * 40);
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final selectedIndex = answers[q.id];
      final isCorrect = selectedIndex == q.correctIndex;

      buffer.writeln('Q${i + 1}: ${q.text}');
      buffer.writeln('  Difficulty: ${q.difficulty.name}');
      buffer.writeln('  Category: ${q.category}');
      buffer.writeln('  Options:');
      for (var j = 0; j < q.options.length; j++) {
        buffer.write('    ${j + 1}. ${q.options[j]}');
        if (j == q.correctIndex) buffer.write(' (Correct)');
        if (j == selectedIndex) buffer.write(' (Your choice)');
        buffer.writeln();
      }
      buffer.writeln('  Result: ${isCorrect ? '✓ Correct' : '✗ Incorrect'}');
      if (q.explanation != null && q.explanation!.isNotEmpty) {
        buffer.writeln('  AI Explanation: ${q.explanation}');
      }
      buffer.writeln();
    }

    // Footer
    buffer.writeln('=' * 40);
    buffer.writeln('Generated by Mind Spark App');
    buffer.writeln('Thank you for taking the quiz!');

    return buffer.toString();
  }

}