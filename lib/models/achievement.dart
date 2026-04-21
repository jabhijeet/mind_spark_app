/// Represents an achievement that users can earn in the app.
class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon; // Icon name or emoji
  final AchievementType type;
  final int targetValue; // Target value to achieve (e.g., 10 quizzes, 100 points)
  final int points; // Points awarded for completing
  final bool isSecret; // Whether the achievement is hidden until earned

  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.type,
    required this.targetValue,
    this.points = 10,
    this.isSecret = false,
  });

  /// Creates a copy of this achievement with updated values.
  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    AchievementType? type,
    int? targetValue,
    int? points,
    bool? isSecret,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      type: type ?? this.type,
      targetValue: targetValue ?? this.targetValue,
      points: points ?? this.points,
      isSecret: isSecret ?? this.isSecret,
    );
  }

  /// Converts the achievement to a map for serialization.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'type': type.name,
      'targetValue': targetValue,
      'points': points,
      'isSecret': isSecret,
    };
  }

  /// Creates an achievement from a map.
  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      icon: map['icon'] as String,
      type: AchievementType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AchievementType.quizCompletion,
      ),
      targetValue: map['targetValue'] as int,
      points: map['points'] as int? ?? 10,
      isSecret: map['isSecret'] as bool? ?? false,
    );
  }

  @override
  String toString() {
    return 'Achievement(id: $id, title: $title, type: $type, target: $targetValue)';
  }
}

/// Types of achievements users can earn.
enum AchievementType {
  quizCompletion, // Complete a certain number of quizzes
  perfectScore, // Get a perfect score on a quiz
  streak, // Maintain a daily streak
  speedRun, // Complete a quiz quickly
  difficultyMaster, // Complete quizzes on all difficulties
  categoryExpert, // Answer questions correctly in a specific category
  pointMilestone, // Reach a certain total points milestone
  consistency, // Complete quizzes multiple days in a row
}

/// Predefined achievements for the Mind Spark app.
class Achievements {
  // Quiz completion achievements
  static final firstQuiz = Achievement(
    id: 'first_quiz',
    title: 'First Steps',
    description: 'Complete your first quiz',
    icon: '🚀',
    type: AchievementType.quizCompletion,
    targetValue: 1,
    points: 10,
  );

  static final quizNovice = Achievement(
    id: 'quiz_novice',
    title: 'Quiz Novice',
    description: 'Complete 5 quizzes',
    icon: '📚',
    type: AchievementType.quizCompletion,
    targetValue: 5,
    points: 25,
  );

  static final quizExpert = Achievement(
    id: 'quiz_expert',
    title: 'Quiz Expert',
    description: 'Complete 25 quizzes',
    icon: '🏆',
    type: AchievementType.quizCompletion,
    targetValue: 25,
    points: 100,
  );

  static final quizMaster = Achievement(
    id: 'quiz_master',
    title: 'Quiz Master',
    description: 'Complete 100 quizzes',
    icon: '👑',
    type: AchievementType.quizCompletion,
    targetValue: 100,
    points: 500,
  );

  // Perfect score achievements
  static final firstPerfectScore = Achievement(
    id: 'first_perfect',
    title: 'Flawless Victory',
    description: 'Get a perfect score on any quiz',
    icon: '⭐',
    type: AchievementType.perfectScore,
    targetValue: 1,
    points: 50,
  );

  static final perfectStreak = Achievement(
    id: 'perfect_streak',
    title: 'Perfectionist',
    description: 'Get 3 perfect scores in a row',
    icon: '🌟🌟🌟',
    type: AchievementType.perfectScore,
    targetValue: 3,
    points: 150,
    isSecret: true,
  );

  // Streak achievements
  static final threeDayStreak = Achievement(
    id: 'three_day_streak',
    title: 'Consistent Learner',
    description: 'Maintain a 3-day quiz streak',
    icon: '🔥',
    type: AchievementType.streak,
    targetValue: 3,
    points: 30,
  );

  static final sevenDayStreak = Achievement(
    id: 'seven_day_streak',
    title: 'Weekly Warrior',
    description: 'Maintain a 7-day quiz streak',
    icon: '🔥🔥',
    type: AchievementType.streak,
    targetValue: 7,
    points: 70,
  );

  static final thirtyDayStreak = Achievement(
    id: 'thirty_day_streak',
    title: 'Monthly Master',
    description: 'Maintain a 30-day quiz streak',
    icon: '🔥🔥🔥',
    type: AchievementType.streak,
    targetValue: 30,
    points: 300,
  );

  // Speed achievements
  static final speedDemon = Achievement(
    id: 'speed_demon',
    title: 'Speed Demon',
    description: 'Complete a quiz in under 2 minutes',
    icon: '⚡',
    type: AchievementType.speedRun,
    targetValue: 1,
    points: 40,
    isSecret: true,
  );

  // Difficulty achievements
  static final easyComplete = Achievement(
    id: 'easy_complete',
    title: 'Easy Does It',
    description: 'Complete a quiz on Easy difficulty',
    icon: '😊',
    type: AchievementType.difficultyMaster,
    targetValue: 1,
    points: 15,
  );

  static final mediumComplete = Achievement(
    id: 'medium_complete',
    title: 'Middle Ground',
    description: 'Complete a quiz on Medium difficulty',
    icon: '😐',
    type: AchievementType.difficultyMaster,
    targetValue: 1,
    points: 25,
  );

  static final hardComplete = Achievement(
    id: 'hard_complete',
    title: 'Brain Buster',
    description: 'Complete a quiz on Hard difficulty',
    icon: '😅',
    type: AchievementType.difficultyMaster,
    targetValue: 1,
    points: 50,
  );

  static final difficultyMaster = Achievement(
    id: 'difficulty_master',
    title: 'Difficulty Master',
    description: 'Complete quizzes on all difficulty levels',
    icon: '🎯',
    type: AchievementType.difficultyMaster,
    targetValue: 3,
    points: 100,
  );

  // Point milestones
  static final hundredPoints = Achievement(
    id: 'hundred_points',
    title: 'Centurion',
    description: 'Earn 100 total points',
    icon: '💯',
    type: AchievementType.pointMilestone,
    targetValue: 100,
    points: 20,
  );

  static final thousandPoints = Achievement(
    id: 'thousand_points',
    title: 'Millennial',
    description: 'Earn 1,000 total points',
    icon: '🏅',
    type: AchievementType.pointMilestone,
    targetValue: 1000,
    points: 100,
  );

  // Category achievements
  static final logicExpert = Achievement(
    id: 'logic_expert',
    title: 'Logic Expert',
    description: 'Answer 20 logical reasoning questions correctly',
    icon: '🧠',
    type: AchievementType.categoryExpert,
    targetValue: 20,
    points: 75,
  );

  static final mathWhiz = Achievement(
    id: 'math_whiz',
    title: 'Math Whiz',
    description: 'Answer 20 quantitative aptitude questions correctly',
    icon: '📐',
    type: AchievementType.categoryExpert,
    targetValue: 20,
    points: 75,
  );

  /// Returns all available achievements.
  static List<Achievement> getAll() {
    return [
      firstQuiz,
      quizNovice,
      quizExpert,
      quizMaster,
      firstPerfectScore,
      perfectStreak,
      threeDayStreak,
      sevenDayStreak,
      thirtyDayStreak,
      speedDemon,
      easyComplete,
      mediumComplete,
      hardComplete,
      difficultyMaster,
      hundredPoints,
      thousandPoints,
      logicExpert,
      mathWhiz,
    ];
  }

  /// Returns achievements by type.
  static List<Achievement> getByType(AchievementType type) {
    return getAll().where((achievement) => achievement.type == type).toList();
  }

  /// Finds an achievement by its ID.
  static Achievement? findById(String id) {
    return getAll().firstWhere((achievement) => achievement.id == id);
  }
}