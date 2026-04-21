import 'package:mind_spark_app/models/difficulty.dart';
import 'package:mind_spark_app/models/category.dart';

enum MediaType {
  none,
  image,
  audio,
  video
}

class Question {
  final String id;
  final String text;
  final List<String> options;
  final int correctIndex;
  final Difficulty difficulty;
  final Category? category;
  final String? explanation;
  final MediaType mediaType;
  final String? mediaUrl;

  const Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctIndex,
    this.difficulty = Difficulty.medium,
    this.category,
    this.explanation,
    this.mediaType = MediaType.none,
    this.mediaUrl,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'] as String,
      text: json['text'] as String,
      options: List<String>.from(json['options'] as List),
      correctIndex: json['correctIndex'] as int,
      difficulty: Difficulty.values.firstWhere(
        (d) => d.name == json['difficulty'],
        orElse: () => Difficulty.medium,
      ),
      category: json['category'] != null
          ? Category.fromString(json['category'] as String)
          : null,
      explanation: json['explanation'] as String?,
      mediaType: json['mediaType'] != null 
          ? MediaType.values.firstWhere(
              (m) => m.name == json['mediaType'],
              orElse: () => MediaType.none,
            )
          : MediaType.none,
      mediaUrl: json['mediaUrl'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'text': text,
      'options': options,
      'correctIndex': correctIndex,
      'difficulty': difficulty.name,
      'category': category?.name,
      'explanation': explanation,
      'mediaType': mediaType.name,
      'mediaUrl': mediaUrl,
    };
  }
}