import 'package:flutter/material.dart';
import '../models/difficulty.dart';
import '../core/app_theme.dart';

/// Reusable difficulty chip widget used across screens.
class DifficultyChip extends StatelessWidget {
  final String difficulty;
  final double fontSize;

  const DifficultyChip({
    super.key,
    required this.difficulty,
    this.fontSize = 12,
  });

  factory DifficultyChip.fromDifficulty(Difficulty difficulty, {double fontSize = 12}) {
    return DifficultyChip(difficulty: difficulty.name, fontSize: fontSize);
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    
    return Chip(
      label: Text(
        difficulty,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      backgroundColor: AppTheme.getDifficultyColor(difficulty, brightness),
      padding: EdgeInsets.zero,
      side: BorderSide.none,
    );
  }

  /// Legacy method for backward compatibility
  static Color getDifficultyColor(String difficulty) {
    // Default to light theme for backward compatibility
    return AppTheme.getDifficultyColor(difficulty, Brightness.light);
  }
}
