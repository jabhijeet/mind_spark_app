import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

/// Service for handling voice-based interactions.
/// Provides speech recognition (speech-to-text) and text-to-speech capabilities.
class VoiceService {
  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  
  bool _isSpeechAvailable = false;
  bool _isListening = false;
  bool _isSpeaking = false;
  String _lastRecognizedText = '';
  
  bool get isSpeechAvailable => _isSpeechAvailable;
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  String get lastRecognizedText => _lastRecognizedText;
  
  /// Initialize speech recognition and text-to-speech.
  Future<void> initialize() async {
    try {
      // Initialize speech recognition
      _isSpeechAvailable = await _speech.initialize(
        onStatus: (status) => debugPrint('Speech status: $status'),
        onError: (error) => debugPrint('Speech error: $error'),
      );
      
      if (_isSpeechAvailable) {
        debugPrint('Speech recognition initialized successfully');
      } else {
        debugPrint('Speech recognition not available on this device');
      }
      
      // Initialize text-to-speech
      await _tts.setLanguage('en-US');
      await _tts.setSpeechRate(0.5); // Slightly slower for clarity
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      
      // Set completion handler
      _tts.setCompletionHandler(() {
        _isSpeaking = false;
        debugPrint('TTS completed');
      });
      
      _tts.setErrorHandler((msg) {
        _isSpeaking = false;
        debugPrint('TTS error: $msg');
      });
      
      debugPrint('Text-to-speech initialized successfully');
    } catch (e) {
      debugPrint('Failed to initialize voice service: $e');
      _isSpeechAvailable = false;
    }
  }
  
  /// Start listening for speech input.
  /// Returns recognized text through callback.
  Future<void> startListening({
    required Function(String text) onResult,
    Function()? onListeningStarted,
    Function()? onListeningStopped,
    Function(String error)? onError,
  }) async {
    if (!_isSpeechAvailable) {
      onError?.call('Speech recognition not available');
      return;
    }
    
    if (_isListening) {
      await stopListening();
    }
    
    try {
      _isListening = true;
      onListeningStarted?.call();
      
      await _speech.listen(
        onResult: (result) {
          if (result.finalResult) {
            _lastRecognizedText = result.recognizedWords;
            onResult(_lastRecognizedText);
            debugPrint('Recognized: $_lastRecognizedText');
          }
        },
        listenFor: const Duration(seconds: 30),
        pauseFor: const Duration(seconds: 3),
        localeId: 'en_US',
        onSoundLevelChange: (level) {
          // Optional: Could use for visual feedback
        },
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,
          cancelOnError: true,
          listenMode: stt.ListenMode.confirmation,
        ),
      );
    } catch (e) {
      _isListening = false;
      onError?.call('Failed to start listening: $e');
    }
  }
  
  /// Stop listening for speech input.
  Future<void> stopListening() async {
    if (_isListening) {
      await _speech.stop();
      _isListening = false;
      debugPrint('Stopped listening');
    }
  }
  
  /// Speak the given text using text-to-speech.
  Future<void> speak(String text, {
    Function()? onStart,
    Function()? onComplete,
    Function(String error)? onError,
  }) async {
    if (text.isEmpty) return;
    
    try {
      _isSpeaking = true;
      onStart?.call();
      
      await _tts.speak(text);
      
      // Note: Completion is handled by the completion handler set in initialize()
      if (onComplete != null) {
        // Wait for speech to complete (approximate)
        await Future.delayed(Duration(milliseconds: text.length * 100));
        onComplete();
      }
    } catch (e) {
      _isSpeaking = false;
      onError?.call('Failed to speak text: $e');
    }
  }
  
  /// Stop speaking.
  Future<void> stopSpeaking() async {
    if (_isSpeaking) {
      await _tts.stop();
      _isSpeaking = false;
      debugPrint('Stopped speaking');
    }
  }
  
  /// Read a question aloud with options.
  /// Format: "Question: [question text]. Options: A) [option1], B) [option2], C) [option3], D) [option4]"
  Future<void> speakQuestion(String question, List<String> options) async {
    final formattedText = _formatQuestionForSpeech(question, options);
    await speak(formattedText);
  }
  
  /// Read answer options only.
  Future<void> speakOptions(List<String> options) async {
    final optionsText = _formatOptionsForSpeech(options);
    await speak(optionsText);
  }
  
  /// Process voice answer and return the selected option index (0-3).
  /// Returns -1 if no valid option recognized.
  int processVoiceAnswer(String recognizedText, List<String> options) {
    if (recognizedText.isEmpty) return -1;
    
    final text = recognizedText.toLowerCase().trim();
    
    // Check for option letters (A, B, C, D)
    if (text.contains('a)') || text.contains('option a') || text.contains('a.')) {
      return 0;
    } else if (text.contains('b)') || text.contains('option b') || text.contains('b.')) {
      return 1;
    } else if (text.contains('c)') || text.contains('option c') || text.contains('c.')) {
      return 2;
    } else if (text.contains('d)') || text.contains('option d') || text.contains('d.')) {
      return 3;
    }
    
    // Check for option numbers (1, 2, 3, 4)
    if (text.contains('1') || text.contains('one') || text.contains('first')) {
      return 0;
    } else if (text.contains('2') || text.contains('two') || text.contains('second')) {
      return 1;
    } else if (text.contains('3') || text.contains('three') || text.contains('third')) {
      return 2;
    } else if (text.contains('4') || text.contains('four') || text.contains('fourth')) {
      return 3;
    }
    
    // Try to match option text
    for (int i = 0; i < options.length; i++) {
      final option = options[i].toLowerCase();
      // Check if recognized text contains key words from the option
      final words = option.split(' ');
      for (final word in words) {
        if (word.length > 3 && text.contains(word)) {
          return i;
        }
      }
    }
    
    return -1;
  }
  
  /// Check if device supports voice features.
  Future<bool> checkVoiceSupport() async {
    if (!_isSpeechAvailable) {
      await initialize();
    }
    return _isSpeechAvailable;
  }
  
  /// Toggle listening state.
  Future<void> toggleListening({
    required Function(String text) onResult,
    Function()? onListeningStarted,
    Function()? onListeningStopped,
    Function(String error)? onError,
  }) async {
    if (_isListening) {
      await stopListening();
      onListeningStopped?.call();
    } else {
      await startListening(
        onResult: onResult,
        onListeningStarted: onListeningStarted,
        onError: onError,
      );
    }
  }
  
  /// Clean up resources.
  void dispose() {
    _speech.cancel();
    _tts.stop();
  }
  
  // Helper methods
  
  String _formatQuestionForSpeech(String question, List<String> options) {
    final buffer = StringBuffer();
    buffer.write('Question: ');
    buffer.write(question);
    buffer.write('. Options: ');
    
    for (int i = 0; i < options.length; i++) {
      final letter = String.fromCharCode(65 + i); // A, B, C, D
      buffer.write('$letter) ${options[i]}');
      if (i < options.length - 1) {
        buffer.write(', ');
      }
    }
    
    return buffer.toString();
  }
  
  String _formatOptionsForSpeech(List<String> options) {
    final buffer = StringBuffer();
    buffer.write('Options: ');
    
    for (int i = 0; i < options.length; i++) {
      final letter = String.fromCharCode(65 + i); // A, B, C, D
      buffer.write('$letter) ${options[i]}');
      if (i < options.length - 1) {
        buffer.write(', ');
      }
    }
    
    return buffer.toString();
  }
}