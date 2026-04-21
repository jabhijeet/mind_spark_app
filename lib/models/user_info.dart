class UserInfo {
  final String? name;
  final int? age;
  final String? country;
  final String? gender;
  final int questionCount;
  final String? language;
  final String? purpose; // 'fun' or 'assessment'

  UserInfo({
    this.name,
    this.age,
    this.country,
    this.gender,
    required this.questionCount,
    this.language,
    this.purpose,
  });

  UserInfo copyWith({
    String? name,
    int? age,
    String? country,
    String? gender,
    int? questionCount,
    String? language,
    String? purpose,
  }) {
    return UserInfo(
      name: name ?? this.name,
      age: age ?? this.age,
      country: country ?? this.country,
      gender: gender ?? this.gender,
      questionCount: questionCount ?? this.questionCount,
      language: language ?? this.language,
      purpose: purpose ?? this.purpose,
    );
  }

  /// Minimum supported age. Users younger than this cannot take the test.
  static const int minAge = 5;

  /// Returns the age group based on age:
  /// - 5-6: early
  /// - 7-12: elementary
  /// - 13-18: teen
  /// - 19+: adult
  /// Returns null if age is null or below [minAge].
  String? get ageGroup {
    final a = age;
    if (a == null || a < minAge) return null;
    if (a <= 6) return 'early';
    if (a <= 12) return 'elementary';
    if (a <= 18) return 'teen';
    return 'adult';
  }

  /// Suggested question style for the age group.
  /// - 5–6 (early): concrete, short stems, simple language.
  /// - 7–12 (elementary): mixed concrete/abstract, moderate complexity.
  /// - 13+ (teen/adult): abstract reasoning, longer stems permitted.
  String? get questionStyle {
    switch (ageGroup) {
      case 'early':
        return 'concrete_simple';
      case 'elementary':
        return 'mixed';
      case 'teen':
      case 'adult':
        return 'abstract';
      default:
        return null;
    }
  }

  /// Whether the provided age meets the minimum supported age.
  bool get isAgeValid => age != null && age! >= minAge;

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'country': country,
      'gender': gender,
      'questionCount': questionCount,
      'language': language,
      'purpose': purpose,
    };
  }

  @override
  String toString() {
    return 'UserInfo(name: $name, age: $age, country: $country, gender: $gender, questionCount: $questionCount, language: $language, purpose: $purpose)';
  }
}