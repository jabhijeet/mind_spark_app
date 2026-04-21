import 'package:flutter/material.dart';

/// Centralized theme configuration for the Mind Spark app.
/// Provides both light and dark theme definitions.
class AppTheme {
  // Brand colors
  static const Color _primaryLight = Color(0xFF6C63FF);
  static const Color _primaryDark = Color(0xFF9B93FF);
  static const Color _secondaryLight = Color(0xFF00BFA6);
  static const Color _secondaryDark = Color(0xFF64FFDA);

  // Difficulty colors - light theme
  static const Color _easyLight = Color(0xFF4CAF50);
  static const Color _mediumLight = Color(0xFFFF9800);
  static const Color _hardLight = Color(0xFFE53935);
  
  // Difficulty colors - dark theme
  static const Color _easyDark = Color(0xFF66BB6A);
  static const Color _mediumDark = Color(0xFFFFB74D);
  static const Color _hardDark = Color(0xFFEF5350);
  
  // Score colors - light theme
  static const Color _excellentLight = Color(0xFF4CAF50);
  static const Color _goodLight = Color(0xFF2196F3);
  static const Color _averageLight = Color(0xFFFF9800);
  static const Color _poorLight = Color(0xFFF44336);
  
  // Score colors - dark theme
  static const Color _excellentDark = Color(0xFF66BB6A);
  static const Color _goodDark = Color(0xFF64B5F6);
  static const Color _averageDark = Color(0xFFFFB74D);
  static const Color _poorDark = Color(0xFFEF5350);
  
  // Status colors - light theme
  static const Color _successLight = Color(0xFF4CAF50);
  static const Color _warningLight = Color(0xFFFF9800);
  static const Color _errorLight = Color(0xFFE53935);
  static const Color _infoLight = Color(0xFF2196F3);
  
  // Status colors - dark theme
  static const Color _successDark = Color(0xFF66BB6A);
  static const Color _warningDark = Color(0xFFFFB74D);
  static const Color _errorDark = Color(0xFFEF5350);
  static const Color _infoDark = Color(0xFF64B5F6);

  /// Light theme configuration.
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryLight,
        brightness: Brightness.light,
        primary: _primaryLight,
        secondary: _secondaryLight,
        surface: const Color(0xFFF8F9FA),
        onSurface: const Color(0xFF1A1A2E),
        primaryContainer: const Color(0xFFE8E6FF),
        onPrimaryContainer: const Color(0xFF1A1A2E),
        secondaryContainer: const Color(0xFFD4F5ED),
        onSecondaryContainer: const Color(0xFF1A1A2E),
        error: const Color(0xFFE53935),
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: const Color(0xFFF8F9FA),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: Colors.white,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _primaryLight;
          }
          return Colors.grey;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _primaryLight.withValues(alpha: 0.4);
          }
          return Colors.grey.withValues(alpha: 0.3);
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: _primaryLight,
        thumbColor: _primaryLight,
        overlayColor: _primaryLight.withValues(alpha: 0.2),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFFE0E0E0),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  /// Dark theme configuration.
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _primaryDark,
        brightness: Brightness.dark,
        primary: _primaryDark,
        secondary: _secondaryDark,
        surface: const Color(0xFF1A1A2E),
        onSurface: const Color(0xFFE8E8F0),
        primaryContainer: const Color(0xFF2D2B55),
        onPrimaryContainer: const Color(0xFFE8E6FF),
        secondaryContainer: const Color(0xFF1A3A35),
        onSecondaryContainer: const Color(0xFFD4F5ED),
        error: const Color(0xFFFF6B6B),
        onError: const Color(0xFF1A1A2E),
      ),
      scaffoldBackgroundColor: const Color(0xFF0F0F23),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF1A1A2E),
        foregroundColor: Color(0xFFE8E8F0),
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        color: const Color(0xFF1E1E36),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: const Color(0xFF2D2B55),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _primaryDark;
          }
          return Colors.grey;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return _primaryDark.withValues(alpha: 0.4);
          }
          return Colors.grey.withValues(alpha: 0.3);
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: _primaryDark,
        thumbColor: _primaryDark,
        overlayColor: _primaryDark.withValues(alpha: 0.2),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF2D2B55),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xFF1E1E36),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      popupMenuTheme: const PopupMenuThemeData(
        color: Color(0xFF1E1E36),
      ),
    );
  }

  /// Get difficulty color based on theme brightness
  static Color getDifficultyColor(String difficulty, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return isLight ? _easyLight : _easyDark;
      case 'medium':
        return isLight ? _mediumLight : _mediumDark;
      case 'hard':
        return isLight ? _hardLight : _hardDark;
      default:
        return isLight ? Colors.grey : Colors.grey.shade600;
    }
  }

  /// Get score color based on percentage and theme brightness
  static Color getScoreColor(double percentage, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    if (percentage >= 90) {
      return isLight ? _excellentLight : _excellentDark;
    } else if (percentage >= 70) {
      return isLight ? _goodLight : _goodDark;
    } else if (percentage >= 50) {
      return isLight ? _averageLight : _averageDark;
    } else {
      return isLight ? _poorLight : _poorDark;
    }
  }

  /// Get status color based on type and theme brightness
  static Color getStatusColor(String type, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    switch (type.toLowerCase()) {
      case 'success':
        return isLight ? _successLight : _successDark;
      case 'warning':
        return isLight ? _warningLight : _warningDark;
      case 'error':
        return isLight ? _errorLight : _errorDark;
      case 'info':
        return isLight ? _infoLight : _infoDark;
      default:
        return isLight ? Colors.grey : Colors.grey.shade600;
    }
  }

  /// Get badge tier color
  static Color getBadgeTierColor(String tier) {
    switch (tier.toLowerCase()) {
      case 'bronze':
        return const Color(0xFFCD7F32);
      case 'silver':
        return const Color(0xFFC0C0C0);
      case 'gold':
        return Colors.amber;
      case 'platinum':
        return const Color(0xFF6C63FF);
      case 'diamond':
        return const Color(0xFF00BCD4);
      default:
        return Colors.grey;
    }
  }

  /// Get comparison level color
  static Color getComparisonLevelColor(String level, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    switch (level) {
      case 'Excellent':
        return isLight ? Colors.green : Colors.green.shade300;
      case 'Great':
        return isLight ? Colors.lightGreen : Colors.lightGreen.shade300;
      case 'Good':
        return isLight ? Colors.blue : Colors.blue.shade300;
      case 'Average':
        return isLight ? Colors.orange : Colors.orange.shade300;
      case 'Needs Practice':
        return isLight ? Colors.red : Colors.red.shade300;
      default:
        return isLight ? Colors.grey : Colors.grey.shade600;
    }
  }
}
