import 'package:mind_spark_app/models/user_info.dart';
import 'package:mind_spark_app/services/iq_calculator.dart';
import 'package:mind_spark_app/services/irt_scoring_service.dart';

/// Service for generating comprehensive performance reports with
/// strength/weakness analysis and actionable recommendations.
class ReportGenerationService {
  /// Generates a comprehensive performance report for a completed test.
  /// 
  /// [userInfo]: User information including age, language, purpose
  /// [responses]: List of IRT response records
  /// [totalTime]: Total time taken for the test in seconds
  /// Returns: Map with detailed report data
  static Future<Map<String, dynamic>> generateReport({
    required UserInfo userInfo,
    required List<IRTResponse> responses,
    required int totalTime,
  }) async {
    if (responses.isEmpty) {
      return _generateEmptyReport(userInfo);
    }

    // Calculate IRT-based metrics
    final irtReport = IQCalculator.calculateIRTReport(responses, userInfo: userInfo);
    
    // Calculate category performance
    final categoryPerformance = IRTScoringService.analyzeCategoryPerformance(responses);
    
    // Identify strengths and weaknesses
    final (strengths, weaknesses) = _identifyStrengthsWeaknesses(categoryPerformance);
    
    // Generate recommendations
    final recommendations = _generateRecommendations(
      strengths: strengths,
      weaknesses: weaknesses,
      irtIq: irtReport['irt_iq'] as int,
      age: userInfo.age ?? 0,
    );

    // Calculate difficulty distribution
    final difficultyDistribution = _calculateDifficultyDistribution(responses);
    
    // Compile final report
    return {
      'user_info': {
        'name': userInfo.name,
        'age': userInfo.age,
        'age_group': userInfo.ageGroup,
        'language': userInfo.language,
        'purpose': userInfo.purpose,
        'country': userInfo.country,
        'gender': userInfo.gender,
      },
      'test_summary': {
        'total_questions': responses.length,
        'correct_answers': responses.where((r) => r.correct).length,
        'accuracy': (responses.where((r) => r.correct).length / responses.length) * 100,
        'total_time_seconds': totalTime,
        'avg_time_per_question': totalTime / responses.length,
      },
      'iq_scores': {
        'irt_iq': irtReport['irt_iq'],
        'traditional_iq': irtReport['traditional_iq'],
        'theta': irtReport['theta'],
        'percentile': irtReport['percentile'],
        'interpretation': irtReport['interpretation'],
        'description': irtReport['description'],
      },
      'measurement_quality': {
        'standard_error': irtReport['standard_error'],
        'confidence_interval': irtReport['confidence_interval'],
      },
      'cognitive_profile': {
        'strengths': strengths,
        'weaknesses': weaknesses,
        'category_performance': categoryPerformance,
      },
      'difficulty_analysis': {
        'distribution': difficultyDistribution,
        'calibration': irtReport['difficulty_calibration'],
      },
      'recommendations': recommendations,
      'timestamp': DateTime.now().toIso8601String(),
      'report_version': '2.0',
    };
  }

  /// Identifies cognitive strengths and weaknesses based on category performance.
  static (List<String>, List<String>) _identifyStrengthsWeaknesses(
    Map<String, double> categoryPerformance,
  ) {
    if (categoryPerformance.isEmpty) {
      return ([], []);
    }

    // Calculate average performance across all categories
    final double average = categoryPerformance.values.reduce((a, b) => a + b) /
                         categoryPerformance.length;
    
    // Identify strengths (performance > average + threshold)
    final strengths = categoryPerformance.entries
        .where((entry) => entry.value > average + 10.0) // 10% above average
        .map((entry) => entry.key)
        .toList();
    
    // Identify weaknesses (performance < average - threshold)
    final weaknesses = categoryPerformance.entries
        .where((entry) => entry.value < average - 10.0) // 10% below average
        .map((entry) => entry.key)
        .toList();

    return (strengths, weaknesses);
  }

  /// Generates actionable recommendations based on performance.
  static List<String> _generateRecommendations({
    required List<String> strengths,
    required List<String> weaknesses,
    required int irtIq,
    required int age,
  }) {
    final recommendations = <String>[];

    // Age-appropriate recommendations
    if (age >= 3 && age <= 6) {
      recommendations.addAll([
        'Focus on visual and game-based learning activities',
        'Use puzzles and pattern recognition games to develop logical thinking',
        'Incorporate storytelling to enhance verbal skills',
      ]);
    } else if (age >= 7 && age <= 12) {
      recommendations.addAll([
        'Practice mixed-style questions to balance concrete and abstract thinking',
        'Use timed practice sessions to improve speed and accuracy',
        'Work on word problems to integrate numerical and verbal reasoning',
      ]);
    } else {
      recommendations.addAll([
        'Challenge yourself with abstract reasoning problems',
        'Practice under time pressure to improve cognitive efficiency',
        'Explore advanced topics in your areas of strength',
      ]);
    }

    // Strength-based recommendations
    if (strengths.isNotEmpty) {
      recommendations.add(
        'Leverage your strength in ${strengths.join(', ')} by exploring advanced topics in these areas',
      );
    }

    // Weakness-based recommendations
    if (weaknesses.isNotEmpty) {
      recommendations.add(
        'Focus on improving ${weaknesses.join(', ')} through targeted practice and foundational exercises',
      );
    }

    // IQ level recommendations
    if (irtIq >= 130) {
      recommendations.add(
        'Consider advanced cognitive challenges and complex problem-solving activities',
      );
    } else if (irtIq >= 110) {
      recommendations.add(
        'Continue regular practice to maintain and further develop cognitive abilities',
      );
    } else if (irtIq >= 90) {
      recommendations.add(
        'Focus on consistent practice across all cognitive domains for balanced development',
      );
    } else {
      recommendations.add(
        'Start with foundational exercises and gradually increase difficulty as skills improve',
      );
    }

    // Add general recommendations
    recommendations.addAll([
      'Practice regularly (15-30 minutes daily) for optimal cognitive development',
      'Review explanations for incorrect answers to understand underlying patterns',
      'Track progress over time to identify improvement areas',
    ]);

    return recommendations;
  }

  /// Calculates difficulty distribution from responses.
  static Map<String, dynamic> _calculateDifficultyDistribution(
    List<IRTResponse> responses,
  ) {
    final distribution = <String, Map<String, dynamic>>{};
    
    for (final response in responses) {
      final difficulty = response.difficulty;
      distribution.putIfAbsent(difficulty, () => {
        'total': 0,
        'correct': 0,
        'incorrect': 0,
        'avg_response_time': 0.0,
      });
      
      final stats = distribution[difficulty]!;
      stats['total'] = (stats['total'] as int) + 1;
      
      if (response.correct) {
        stats['correct'] = (stats['correct'] as int) + 1;
      } else {
        stats['incorrect'] = (stats['incorrect'] as int) + 1;
      }
      
      if (response.responseTime != null) {
        final currentAvg = stats['avg_response_time'] as double;
        final total = stats['total'] as int;
        stats['avg_response_time'] = 
          ((currentAvg * (total - 1)) + response.responseTime!) / total;
      }
    }
    
    // Calculate percentages
    for (final entry in distribution.entries) {
      final stats = entry.value;
      final total = stats['total'] as int;
      final correct = stats['correct'] as int;
      
      if (total > 0) {
        stats['accuracy_percentage'] = (correct / total) * 100;
      } else {
        stats['accuracy_percentage'] = 0.0;
      }
    }
    
    return distribution;
  }

  /// Generates an empty report when no response data is available.
  static Map<String, dynamic> _generateEmptyReport(UserInfo userInfo) {
    return {
      'user_info': {
        'name': userInfo.name,
        'age': userInfo.age,
        'age_group': userInfo.ageGroup,
        'language': userInfo.language,
        'purpose': userInfo.purpose,
        'country': userInfo.country,
        'gender': userInfo.gender,
      },
      'test_summary': {
        'total_questions': 0,
        'correct_answers': 0,
        'accuracy': 0.0,
        'total_time_seconds': 0,
        'avg_time_per_question': 0.0,
      },
      'iq_scores': {
        'irt_iq': 100,
        'traditional_iq': 100,
        'theta': 0.0,
        'percentile': 50.0,
        'interpretation': 'Insufficient Data',
        'description': 'Complete a test to receive personalized IQ assessment',
      },
      'cognitive_profile': {
        'strengths': [],
        'weaknesses': [],
        'category_performance': {},
      },
      'recommendations': [
        'Complete an IQ test to receive personalized assessment and recommendations',
        'The adaptive system will tailor questions to your ability level',
        'Regular practice leads to more accurate cognitive profiling',
      ],
      'timestamp': DateTime.now().toIso8601String(),
      'report_version': '1.0',
      'note': 'No test data available. Complete a test to generate full report.',
    };
  }

  /// Formats report for display in the UI.
  static Map<String, dynamic> formatForDisplay(Map<String, dynamic> report) {
    final display = <String, dynamic>{};
    
    // User info section
    display['user_info'] = report['user_info'];
    
    // Test summary section
    final testSummary = report['test_summary'] as Map<String, dynamic>;
    display['test_summary'] = {
      'total_questions': testSummary['total_questions'],
      'correct_answers': testSummary['correct_answers'],
      'accuracy': '${(testSummary['accuracy'] as double).toStringAsFixed(1)}%',
      'total_time': _formatTime(testSummary['total_time_seconds'] as int),
      'avg_time_per_question':
          '${(testSummary['avg_time_per_question'] as double).toStringAsFixed(1)}s',
    };
    
    // IQ scores section
    final iqScores = report['iq_scores'] as Map<String, dynamic>;
    display['iq_scores'] = {
      'irt_iq': iqScores['irt_iq'],
      'traditional_iq': iqScores['traditional_iq'],
      'percentile': '${(iqScores['percentile'] as double).toStringAsFixed(1)}%',
      'interpretation': iqScores['interpretation'],
      'description': iqScores['description'],
    };
    
    // Cognitive profile section
    final cognitiveProfile = report['cognitive_profile'] as Map<String, dynamic>;
    display['cognitive_profile'] = {
      'strengths': cognitiveProfile['strengths'],
      'weaknesses': cognitiveProfile['weaknesses'],
      'category_performance': cognitiveProfile['category_performance'],
    };
    
    // Recommendations section
    display['recommendations'] = report['recommendations'];
    
    // Additional metadata
    display['timestamp'] = report['timestamp'];
    display['report_version'] = report['report_version'];
    
    return display;
  }

  /// Formats time in seconds to human-readable format.
  static String _formatTime(int seconds) {
    if (seconds < 60) {
      return '$seconds seconds';
    } else if (seconds < 3600) {
      final minutes = seconds ~/ 60;
      final remainingSeconds = seconds % 60;
      return '$minutes minutes ${remainingSeconds}s';
    } else {
      final hours = seconds ~/ 3600;
      final minutes = (seconds % 3600) ~/ 60;
      return '$hours hours $minutes minutes';
    }
  }
}