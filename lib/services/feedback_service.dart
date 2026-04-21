import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing haptic feedback and sound effects.
class FeedbackService {
  static const String _hapticEnabledKey = 'haptic_feedback_enabled';
  static const String _soundEnabledKey = 'sound_effects_enabled';
  
  bool _hapticEnabled = true;
  bool _soundEnabled = true;
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  static final FeedbackService _instance = FeedbackService._internal();
  
  factory FeedbackService() {
    return _instance;
  }
  
  FeedbackService._internal();
  
  /// Initialize the service by loading preferences.
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _hapticEnabled = prefs.getBool(_hapticEnabledKey) ?? true;
    _soundEnabled = prefs.getBool(_soundEnabledKey) ?? true;
  }
  
  /// Check if haptic feedback is enabled.
  bool get isHapticEnabled => _hapticEnabled;
  
  /// Check if sound effects are enabled.
  bool get isSoundEnabled => _soundEnabled;
  
  /// Set haptic feedback enabled state.
  Future<void> setHapticEnabled(bool enabled) async {
    _hapticEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticEnabledKey, enabled);
  }
  
  /// Set sound effects enabled state.
  Future<void> setSoundEnabled(bool enabled) async {
    _soundEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundEnabledKey, enabled);
  }
  
  /// Play a haptic feedback effect.
  Future<void> haptic(HapticFeedbackType type) async {
    if (!_hapticEnabled) return;
    
    try {
      switch (type) {
        case HapticFeedbackType.light:
          await HapticFeedback.lightImpact();
          break;
        case HapticFeedbackType.medium:
          await HapticFeedback.mediumImpact();
          break;
        case HapticFeedbackType.heavy:
          await HapticFeedback.heavyImpact();
          break;
        case HapticFeedbackType.selection:
          await HapticFeedback.selectionClick();
          break;
        case HapticFeedbackType.vibrate:
          await HapticFeedback.vibrate();
          break;
      }
    } catch (e) {
      // Some environments (e.g. unit tests, web) have no haptic support
      debugPrint('Haptic feedback failed: $e');
    }
  }
  
  /// Play a sound effect.
  Future<void> sound(SoundEffectType type) async {
    if (!_soundEnabled) return;
    
    try {
      String? assetPath;
      switch (type) {
        case SoundEffectType.correct:
          assetPath = 'assets/sounds/correct.mp3';
          break;
        case SoundEffectType.incorrect:
          assetPath = 'assets/sounds/incorrect.mp3';
          break;
        case SoundEffectType.buttonClick:
          assetPath = 'assets/sounds/click.mp3';
          break;
        case SoundEffectType.achievement:
          assetPath = 'assets/sounds/achievement.mp3';
          break;
        case SoundEffectType.completion:
          assetPath = 'assets/sounds/completion.mp3';
          break;
        case SoundEffectType.pageTurn:
          assetPath = 'assets/sounds/page_turn.mp3';
          break;
      }
      
      // For now, we'll use system beep sounds since we don't have audio assets
      // In a real app, you would load and play the actual audio files
      // Try to play from assets (if they exist)
      try {
        // Fast check if asset exists to prevent noisy platform errors
        try {
          await rootBundle.load(assetPath);
        } catch (_) {
          // Silent fail if asset not found
          return;
        }
        await _audioPlayer.play(AssetSource(assetPath));
      } catch (e) {
        // Fallback to system sounds or silent
        debugPrint('Sound effect $assetPath not found: $e');
      }
    } catch (e) {
      debugPrint('Sound effect failed: $e');
    }
  }
  
  /// Combined feedback for correct answer.
  Future<void> correctAnswerFeedback() async {
    await Future.wait([
      haptic(HapticFeedbackType.light),
      sound(SoundEffectType.correct),
    ]);
  }
  
  /// Combined feedback for incorrect answer.
  Future<void> incorrectAnswerFeedback() async {
    await Future.wait([
      haptic(HapticFeedbackType.heavy),
      sound(SoundEffectType.incorrect),
    ]);
  }
  
  /// Feedback for button click.
  Future<void> buttonClickFeedback() async {
    await Future.wait([
      haptic(HapticFeedbackType.selection),
      sound(SoundEffectType.buttonClick),
    ]);
  }
  
  /// Feedback for achievement unlocked.
  Future<void> achievementFeedback() async {
    await Future.wait([
      haptic(HapticFeedbackType.medium),
      sound(SoundEffectType.achievement),
    ]);
  }
  
  /// Feedback for quiz completion.
  Future<void> completionFeedback() async {
    await Future.wait([
      haptic(HapticFeedbackType.vibrate),
      sound(SoundEffectType.completion),
    ]);
  }
  
  /// Feedback for page navigation.
  Future<void> pageTurnFeedback() async {
    await Future.wait([
      haptic(HapticFeedbackType.selection),
      sound(SoundEffectType.pageTurn),
    ]);
  }
  
  /// Dispose resources.
  void dispose() {
    _audioPlayer.dispose();
  }
}

/// Types of haptic feedback.
enum HapticFeedbackType {
  light,
  medium,
  heavy,
  selection,
  vibrate,
}

/// Types of sound effects.
enum SoundEffectType {
  correct,
  incorrect,
  buttonClick,
  achievement,
  completion,
  pageTurn,
}