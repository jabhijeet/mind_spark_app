/// Represents a visual badge that users can earn and display.
class Badge {
  final String id;
  final String name;
  final String description;
  final String icon; // Emoji or icon name
  final BadgeTier tier;
  final DateTime? earnedAt;
  final String? achievementId; // Associated achievement ID if any

  const Badge({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.tier,
    this.earnedAt,
    this.achievementId,
  });

  /// Whether this badge has been earned by the user.
  bool get isEarned => earnedAt != null;

  /// Creates a copy of this badge with updated values.
  Badge copyWith({
    String? id,
    String? name,
    String? description,
    String? icon,
    BadgeTier? tier,
    DateTime? earnedAt,
    String? achievementId,
  }) {
    return Badge(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      tier: tier ?? this.tier,
      earnedAt: earnedAt ?? this.earnedAt,
      achievementId: achievementId ?? this.achievementId,
    );
  }

  /// Converts the badge to a map for serialization.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'tier': tier.name,
      'earnedAt': earnedAt?.toIso8601String(),
      'achievementId': achievementId,
    };
  }

  /// Creates a badge from a map.
  factory Badge.fromMap(Map<String, dynamic> map) {
    return Badge(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      icon: map['icon'] as String,
      tier: BadgeTier.values.firstWhere(
        (e) => e.name == map['tier'],
        orElse: () => BadgeTier.bronze,
      ),
      earnedAt: map['earnedAt'] != null
          ? DateTime.parse(map['earnedAt'] as String)
          : null,
      achievementId: map['achievementId'] as String?,
    );
  }

  @override
  String toString() {
    return 'Badge(id: $id, name: $name, tier: $tier, earned: $isEarned)';
  }
}

/// Tier/rarity of badges.
enum BadgeTier {
  bronze,
  silver,
  gold,
  platinum,
  diamond,
}

/// Predefined badges for the Mind Spark app.
class Badges {
  // Completion badges
  static final firstQuizBadge = Badge(
    id: 'badge_first_quiz',
    name: 'First Quiz',
    description: 'Completed your first quiz',
    icon: '🎯',
    tier: BadgeTier.bronze,
    achievementId: 'first_quiz',
  );

  static final quizNoviceBadge = Badge(
    id: 'badge_quiz_novice',
    name: 'Quiz Novice',
    description: 'Completed 5 quizzes',
    icon: '📚',
    tier: BadgeTier.bronze,
    achievementId: 'quiz_novice',
  );

  static final quizExpertBadge = Badge(
    id: 'badge_quiz_expert',
    name: 'Quiz Expert',
    description: 'Completed 25 quizzes',
    icon: '🏆',
    tier: BadgeTier.silver,
    achievementId: 'quiz_expert',
  );

  static final quizMasterBadge = Badge(
    id: 'badge_quiz_master',
    name: 'Quiz Master',
    description: 'Completed 100 quizzes',
    icon: '👑',
    tier: BadgeTier.gold,
    achievementId: 'quiz_master',
  );

  // Perfect score badges
  static final perfectScoreBadge = Badge(
    id: 'badge_perfect_score',
    name: 'Perfect Score',
    description: 'Got a perfect score on a quiz',
    icon: '⭐',
    tier: BadgeTier.silver,
    achievementId: 'first_perfect',
  );

  // Streak badges
  static final threeDayStreakBadge = Badge(
    id: 'badge_three_day_streak',
    name: '3-Day Streak',
    description: 'Maintained a 3-day quiz streak',
    icon: '🔥',
    tier: BadgeTier.bronze,
    achievementId: 'three_day_streak',
  );

  static final sevenDayStreakBadge = Badge(
    id: 'badge_seven_day_streak',
    name: '7-Day Streak',
    description: 'Maintained a 7-day quiz streak',
    icon: '🔥🔥',
    tier: BadgeTier.silver,
    achievementId: 'seven_day_streak',
  );

  static final thirtyDayStreakBadge = Badge(
    id: 'badge_thirty_day_streak',
    name: '30-Day Streak',
    description: 'Maintained a 30-day quiz streak',
    icon: '🔥🔥🔥',
    tier: BadgeTier.gold,
    achievementId: 'thirty_day_streak',
  );

  // Difficulty badges
  static final easyBadge = Badge(
    id: 'badge_easy',
    name: 'Easy Mode',
    description: 'Completed an Easy difficulty quiz',
    icon: '😊',
    tier: BadgeTier.bronze,
    achievementId: 'easy_complete',
  );

  static final mediumBadge = Badge(
    id: 'badge_medium',
    name: 'Medium Mode',
    description: 'Completed a Medium difficulty quiz',
    icon: '😐',
    tier: BadgeTier.bronze,
    achievementId: 'medium_complete',
  );

  static final hardBadge = Badge(
    id: 'badge_hard',
    name: 'Hard Mode',
    description: 'Completed a Hard difficulty quiz',
    icon: '😅',
    tier: BadgeTier.silver,
    achievementId: 'hard_complete',
  );

  static final difficultyMasterBadge = Badge(
    id: 'badge_difficulty_master',
    name: 'Difficulty Master',
    description: 'Completed quizzes on all difficulty levels',
    icon: '🎯',
    tier: BadgeTier.gold,
    achievementId: 'difficulty_master',
  );

  // Special badges
  static final speedDemonBadge = Badge(
    id: 'badge_speed_demon',
    name: 'Speed Demon',
    description: 'Completed a quiz in under 2 minutes',
    icon: '⚡',
    tier: BadgeTier.silver,
    achievementId: 'speed_demon',
  );

  static final logicExpertBadge = Badge(
    id: 'badge_logic_expert',
    name: 'Logic Expert',
    description: 'Answered 20 logical reasoning questions correctly',
    icon: '🧠',
    tier: BadgeTier.silver,
    achievementId: 'logic_expert',
  );

  static final mathWhizBadge = Badge(
    id: 'badge_math_whiz',
    name: 'Math Whiz',
    description: 'Answered 20 quantitative aptitude questions correctly',
    icon: '📐',
    tier: BadgeTier.silver,
    achievementId: 'math_whiz',
  );

  /// Returns all available badges.
  static List<Badge> getAll() {
    return [
      firstQuizBadge,
      quizNoviceBadge,
      quizExpertBadge,
      quizMasterBadge,
      perfectScoreBadge,
      threeDayStreakBadge,
      sevenDayStreakBadge,
      thirtyDayStreakBadge,
      easyBadge,
      mediumBadge,
      hardBadge,
      difficultyMasterBadge,
      speedDemonBadge,
      logicExpertBadge,
      mathWhizBadge,
    ];
  }

  /// Returns badges by tier.
  static List<Badge> getByTier(BadgeTier tier) {
    return getAll().where((badge) => badge.tier == tier).toList();
  }

  /// Finds a badge by its ID.
  static Badge? findById(String id) {
    return getAll().firstWhere((badge) => badge.id == id);
  }

  /// Finds badges associated with an achievement.
  static List<Badge> findByAchievementId(String achievementId) {
    return getAll()
        .where((badge) => badge.achievementId == achievementId)
        .toList();
  }
}