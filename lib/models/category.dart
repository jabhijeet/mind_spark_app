/// Category enum for IQ test question types
/// Based on the three mini-agents concept: Patterns, Sequences, Analogies, Visual/spatial reasoning
enum Category {
  patterns(
    displayName: 'Pattern Recognition',
    description: 'Identify visual or logical patterns and predict the next element',
  ),
  sequences(
    displayName: 'Number & Letter Sequences',
    description: 'Continue number or letter sequences by identifying the underlying rule',
  ),
  analogy(
    displayName: 'Verbal & Visual Analogies',
    description: 'Solve analogies by identifying relationships between concepts',
  ),
  visualSpatial(
    displayName: 'Visual-Spatial Reasoning',
    description: 'Manipulate and reason about shapes, rotations, and spatial relationships',
  );

  final String displayName;
  final String description;

  const Category({
    required this.displayName,
    required this.description,
  });

  /// Get category from string name
  static Category? fromString(String? name) {
    if (name == null) return null;
    try {
      return Category.values.firstWhere(
        (c) => c.name == name.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  /// Convert to string for JSON serialization
  String toJson() => name;

  /// Get all categories as strings for UI display
  static List<String> get displayNames =>
      Category.values.map((c) => c.displayName).toList();

  /// Get category by display name
  static Category? fromDisplayName(String displayName) {
    return Category.values.firstWhere(
      (c) => c.displayName == displayName,
      orElse: () => Category.patterns,
    );
  }

  /// Get a short description of what this category tests
  String get cognitiveSkill {
    switch (this) {
      case Category.patterns:
        return 'Pattern recognition, inductive reasoning, rule identification';
      case Category.sequences:
        return 'Sequential reasoning, numerical/verbal fluency, rule application';
      case Category.analogy:
        return 'Relational reasoning, semantic understanding, conceptual mapping';
      case Category.visualSpatial:
        return 'Spatial visualization, mental rotation, geometric reasoning';
    }
  }

  /// Get appropriate age range for this category
  String get ageRange {
    switch (this) {
      case Category.patterns:
        return 'All ages (5+)';
      case Category.sequences:
        return '8+ (requires basic numeracy/literacy)';
      case Category.analogy:
        return '10+ (requires vocabulary/conceptual knowledge)';
      case Category.visualSpatial:
        return '7+ (varies by complexity)';
    }
  }

  /// Get example question for this category
  String get exampleQuestion {
    switch (this) {
      case Category.patterns:
        return 'What comes next in the pattern: △, □, ○, △, □, ○, ?';
      case Category.sequences:
        return 'Continue the sequence: 2, 4, 8, 16, ?';
      case Category.analogy:
        return 'Dog is to puppy as cat is to: ?';
      case Category.visualSpatial:
        return 'Which shape is the rotation of the given shape?';
    }
  }
}