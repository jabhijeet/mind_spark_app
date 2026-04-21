import 'package:mind_spark_app/models/achievement.dart';

/// Tracks a user's progress toward a specific achievement.
class AchievementProgress {
  final String achievementId;
  final int currentValue;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime lastUpdated;

  const AchievementProgress({
    required this.achievementId,
    required this.currentValue,
    required this.isCompleted,
    this.completedAt,
    required this.lastUpdated,
  });

  /// Creates a copy of this progress with updated values.
  AchievementProgress copyWith({
    String? achievementId,
    int? currentValue,
    bool? isCompleted,
    DateTime? completedAt,
    DateTime? lastUpdated,
  }) {
    return AchievementProgress(
      achievementId: achievementId ?? this.achievementId,
      currentValue: currentValue ?? this.currentValue,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: completedAt ?? this.completedAt,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Increments the progress value by the specified amount.
  AchievementProgress increment(int amount, DateTime timestamp) {
    final newValue = currentValue + amount;
    final achievement = Achievements.findById(achievementId);
    final isNowCompleted = !isCompleted && achievement != null && newValue >= achievement.targetValue;
    
    return copyWith(
      currentValue: newValue,
      isCompleted: isNowCompleted,
      completedAt: isNowCompleted ? timestamp : completedAt,
      lastUpdated: timestamp,
    );
  }

  /// Converts the progress to a map for serialization.
  Map<String, dynamic> toMap() {
    return {
      'achievementId': achievementId,
      'currentValue': currentValue,
      'isCompleted': isCompleted,
      'completedAt': completedAt?.toIso8601String(),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  /// Creates progress from a map.
  factory AchievementProgress.fromMap(Map<String, dynamic> map) {
    return AchievementProgress(
      achievementId: map['achievementId'] as String,
      currentValue: map['currentValue'] as int,
      isCompleted: map['isCompleted'] as bool,
      completedAt: map['completedAt'] != null
          ? DateTime.parse(map['completedAt'] as String)
          : null,
      lastUpdated: DateTime.parse(map['lastUpdated'] as String),
    );
  }

  @override
  String toString() {
    return 'AchievementProgress(achievementId: $achievementId, progress: $currentValue, completed: $isCompleted)';
  }
}

/// Represents a user's earned badge with metadata.
class EarnedBadge {
  final String badgeId;
  final DateTime earnedAt;
  final bool isNew; // Whether the badge is newly earned and should be highlighted

  const EarnedBadge({
    required this.badgeId,
    required this.earnedAt,
    this.isNew = false,
  });

  /// Creates a copy of this earned badge with updated values.
  EarnedBadge copyWith({
    String? badgeId,
    DateTime? earnedAt,
    bool? isNew,
  }) {
    return EarnedBadge(
      badgeId: badgeId ?? this.badgeId,
      earnedAt: earnedAt ?? this.earnedAt,
      isNew: isNew ?? this.isNew,
    );
  }

  /// Converts the earned badge to a map for serialization.
  Map<String, dynamic> toMap() {
    return {
      'badgeId': badgeId,
      'earnedAt': earnedAt.toIso8601String(),
      'isNew': isNew,
    };
  }

  /// Creates an earned badge from a map.
  factory EarnedBadge.fromMap(Map<String, dynamic> map) {
    return EarnedBadge(
      badgeId: map['badgeId'] as String,
      earnedAt: DateTime.parse(map['earnedAt'] as String),
      isNew: map['isNew'] as bool? ?? false,
    );
  }

  @override
  String toString() {
    return 'EarnedBadge(badgeId: $badgeId, earnedAt: $earnedAt)';
  }
}

/// Tracks a user's daily streak for quiz completion.
class Streak {
  final int currentStreak; // Current consecutive days
  final int longestStreak; // Longest streak ever achieved
  final DateTime lastActivityDate; // Last date user completed a quiz

  const Streak({
    required this.currentStreak,
    required this.longestStreak,
    required this.lastActivityDate,
  });

  /// Creates a copy of this streak with updated values.
  Streak copyWith({
    int? currentStreak,
    int? longestStreak,
    DateTime? lastActivityDate,
  }) {
    return Streak(
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastActivityDate: lastActivityDate ?? this.lastActivityDate,
    );
  }

  /// Updates the streak based on a new activity date.
  /// Returns the updated streak and whether the streak was extended.
  (Streak, bool) updateForActivity(DateTime activityDate) {
    final normalizedActivityDate = DateTime(
      activityDate.year,
      activityDate.month,
      activityDate.day,
    );
    final normalizedLastDate = DateTime(
      lastActivityDate.year,
      lastActivityDate.month,
      lastActivityDate.day,
    );

    // Calculate days difference
    final daysDifference = normalizedActivityDate.difference(normalizedLastDate).inDays;

    int newCurrentStreak = currentStreak;
    bool streakExtended = false;

    if (daysDifference == 1) {
      // Consecutive day - extend streak
      newCurrentStreak = currentStreak + 1;
      streakExtended = true;
    } else if (daysDifference > 1) {
      // Streak broken - reset to 1
      newCurrentStreak = 1;
    } else if (daysDifference == 0) {
      // Same day - keep current streak
      newCurrentStreak = currentStreak;
    } else {
      // Should not happen (activity in the past)
      newCurrentStreak = currentStreak;
    }

    final newLongestStreak = newCurrentStreak > longestStreak
        ? newCurrentStreak
        : longestStreak;

    return (
      copyWith(
        currentStreak: newCurrentStreak,
        longestStreak: newLongestStreak,
        lastActivityDate: normalizedActivityDate,
      ),
      streakExtended
    );
  }

  /// Converts the streak to a map for serialization.
  Map<String, dynamic> toMap() {
    return {
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastActivityDate': lastActivityDate.toIso8601String(),
    };
  }

  /// Creates a streak from a map.
  factory Streak.fromMap(Map<String, dynamic> map) {
    return Streak(
      currentStreak: map['currentStreak'] as int,
      longestStreak: map['longestStreak'] as int,
      lastActivityDate: DateTime.parse(map['lastActivityDate'] as String),
    );
  }

  @override
  String toString() {
    return 'Streak(current: $currentStreak, longest: $longestStreak, lastDate: $lastActivityDate)';
  }
}

/// Comprehensive user progress tracking including achievements, badges, and streaks.
class UserProgress {
  final String userId;
  final int totalPoints;
  final int totalQuizzesCompleted;
  final int totalCorrectAnswers;
  final int totalTimeSpentSeconds;
  final Streak streak;
  final Map<String, AchievementProgress> achievementProgress;
  final Map<String, EarnedBadge> earnedBadges;
  final DateTime lastUpdated;

  const UserProgress({
    required this.userId,
    this.totalPoints = 0,
    this.totalQuizzesCompleted = 0,
    this.totalCorrectAnswers = 0,
    this.totalTimeSpentSeconds = 0,
    required this.streak,
    required this.achievementProgress,
    required this.earnedBadges,
    required this.lastUpdated,
  });

  /// Creates an initial user progress for a new user.
  factory UserProgress.initial(String userId) {
    final now = DateTime.now();
    final initialStreak = Streak(
      currentStreak: 0,
      longestStreak: 0,
      lastActivityDate: now.subtract(const Duration(days: 365)), // Far in the past
    );

    // Initialize progress for all achievements
    final progressMap = <String, AchievementProgress>{};
    for (final achievement in Achievements.getAll()) {
      progressMap[achievement.id] = AchievementProgress(
        achievementId: achievement.id,
        currentValue: 0,
        isCompleted: false,
        lastUpdated: now,
      );
    }

    return UserProgress(
      userId: userId,
      streak: initialStreak,
      achievementProgress: progressMap,
      earnedBadges: {},
      lastUpdated: now,
    );
  }

  /// Creates a copy of this user progress with updated values.
  UserProgress copyWith({
    String? userId,
    int? totalPoints,
    int? totalQuizzesCompleted,
    int? totalCorrectAnswers,
    int? totalTimeSpentSeconds,
    Streak? streak,
    Map<String, AchievementProgress>? achievementProgress,
    Map<String, EarnedBadge>? earnedBadges,
    DateTime? lastUpdated,
  }) {
    return UserProgress(
      userId: userId ?? this.userId,
      totalPoints: totalPoints ?? this.totalPoints,
      totalQuizzesCompleted: totalQuizzesCompleted ?? this.totalQuizzesCompleted,
      totalCorrectAnswers: totalCorrectAnswers ?? this.totalCorrectAnswers,
      totalTimeSpentSeconds: totalTimeSpentSeconds ?? this.totalTimeSpentSeconds,
      streak: streak ?? this.streak,
      achievementProgress: achievementProgress ?? this.achievementProgress,
      earnedBadges: earnedBadges ?? this.earnedBadges,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  /// Gets the completion percentage for all achievements.
  double get achievementCompletionPercentage {
    if (achievementProgress.isEmpty) return 0.0;
    final completed = achievementProgress.values.where((p) => p.isCompleted).length;
    return completed / achievementProgress.length;
  }

  /// Gets the number of earned badges.
  int get badgeCount => earnedBadges.length;

  /// Gets a list of newly earned badges (isNew = true).
  List<EarnedBadge> get newBadges {
    return earnedBadges.values.where((badge) => badge.isNew).toList();
  }

  /// Gets a list of completed achievements.
  List<AchievementProgress> get completedAchievements {
    return achievementProgress.values.where((p) => p.isCompleted).toList();
  }

  /// Gets progress for a specific achievement.
  AchievementProgress? getAchievementProgress(String achievementId) {
    return achievementProgress[achievementId];
  }

  /// Checks if a badge has been earned.
  bool hasBadge(String badgeId) {
    return earnedBadges.containsKey(badgeId);
  }

  /// Converts the user progress to a map for serialization.
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'totalPoints': totalPoints,
      'totalQuizzesCompleted': totalQuizzesCompleted,
      'totalCorrectAnswers': totalCorrectAnswers,
      'totalTimeSpentSeconds': totalTimeSpentSeconds,
      'streak': streak.toMap(),
      'achievementProgress': achievementProgress.map(
        (key, value) => MapEntry(key, value.toMap()),
      ),
      'earnedBadges': earnedBadges.map(
        (key, value) => MapEntry(key, value.toMap()),
      ),
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  /// Creates user progress from a map.
  factory UserProgress.fromMap(Map<String, dynamic> map) {
    final achievementProgressMap = <String, AchievementProgress>{};
    final achievementProgressData = map['achievementProgress'] as Map<String, dynamic>? ?? {};
    for (final entry in achievementProgressData.entries) {
      achievementProgressMap[entry.key] = AchievementProgress.fromMap(
        entry.value as Map<String, dynamic>,
      );
    }

    final earnedBadgesMap = <String, EarnedBadge>{};
    final earnedBadgesData = map['earnedBadges'] as Map<String, dynamic>? ?? {};
    for (final entry in earnedBadgesData.entries) {
      earnedBadgesMap[entry.key] = EarnedBadge.fromMap(
        entry.value as Map<String, dynamic>,
      );
    }

    return UserProgress(
      userId: map['userId'] as String,
      totalPoints: map['totalPoints'] as int? ?? 0,
      totalQuizzesCompleted: map['totalQuizzesCompleted'] as int? ?? 0,
      totalCorrectAnswers: map['totalCorrectAnswers'] as int? ?? 0,
      totalTimeSpentSeconds: map['totalTimeSpentSeconds'] as int? ?? 0,
      streak: Streak.fromMap(map['streak'] as Map<String, dynamic>),
      achievementProgress: achievementProgressMap,
      earnedBadges: earnedBadgesMap,
      lastUpdated: DateTime.parse(map['lastUpdated'] as String),
    );
  }

  @override
  String toString() {
    return 'UserProgress(userId: $userId, points: $totalPoints, quizzes: $totalQuizzesCompleted, streak: $streak)';
  }
}

/// Achievement with its current progress.
class AchievementWithProgress {
  final Achievement achievement;
  final AchievementProgress progress;

  AchievementWithProgress({
    required this.achievement,
    required this.progress,
  });

  double get progressPercentage {
    if (achievement.targetValue <= 0) return 0.0;
    return (progress.currentValue / achievement.targetValue).clamp(0.0, 1.0);
  }

  bool get isCompleted => progress.isCompleted;
  bool get isAwarded => progress.isCompleted; // In this model, completed = awarded
}