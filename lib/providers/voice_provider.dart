import 'package:flutter/foundation.dart';
import '../services/voice_service.dart';

/// Provider for voice-based interactions in the quiz.
class VoiceProvider extends ChangeNotifier {
  final VoiceService _voiceService = VoiceService();
  
  bool _isVoiceEnabled = false;
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isVoiceAvailable = false;
  String _lastRecognizedText = '';
  String _statusMessage = '';
  
  bool get isVoiceEnabled => _isVoiceEnabled;
  bool get isListening => _isListening;
  bool get isSpeaking => _isSpeaking;
  bool get isVoiceAvailable => _isVoiceAvailable;
  String get lastRecognizedText => _lastRecognizedText;
  String get statusMessage => _statusMessage;
  
  VoiceProvider() {
    _initialize();
  }
  
  Future<void> _initialize() async {
    try {
      await _voiceService.initialize();
      _isVoiceAvailable = await _voiceService.checkVoiceSupport();
      
      if (_isVoiceAvailable) {
        _statusMessage = 'Voice features available';
        debugPrint('Voice features initialized successfully');
      } else {
        _statusMessage = 'Voice features not available on this device';
        debugPrint('Voice features not available');
      }
    } catch (e) {
      _statusMessage = 'Failed to initialize voice features: $e';
      debugPrint('Failed to initialize voice features: $e');
      _isVoiceAvailable = false;
    }
    
    notifyListeners();
  }
  
  /// Toggle voice mode on/off.
  Future<void> toggleVoiceMode() async {
    if (!_isVoiceAvailable) {
      _statusMessage = 'Voice features not available on this device';
      notifyListeners();
      return;
    }
    
    _isVoiceEnabled = !_isVoiceEnabled;
    
    if (_isVoiceEnabled) {
      _statusMessage = 'Voice mode enabled. Tap microphone to speak answer.';
    } else {
      await stopListening();
      await stopSpeaking();
      _statusMessage = 'Voice mode disabled';
    }
    
    notifyListeners();
  }
  
  /// Start listening for voice answer.
  Future<void> startListening({
    required Function(String text) onResult,
    required Function(int selectedIndex) onAnswerSelected,
    required List<String> options,
  }) async {
    if (!_isVoiceAvailable || !_isVoiceEnabled) {
      _statusMessage = 'Voice mode not enabled or available';
      notifyListeners();
      return;
    }
    
    if (_isListening) {
      await stopListening();
      return;
    }
    
    _isListening = true;
    _statusMessage = 'Listening... Speak your answer';
    notifyListeners();
    
    await _voiceService.startListening(
      onResult: (text) {
        _lastRecognizedText = text;
        _statusMessage = 'Recognized: $text';
        
        // Process the recognized text to find answer
        final selectedIndex = _voiceService.processVoiceAnswer(text, options);
        
        if (selectedIndex >= 0 && selectedIndex < options.length) {
          _statusMessage = 'Selected option ${String.fromCharCode(65 + selectedIndex)}';
          onAnswerSelected(selectedIndex);
        } else {
          _statusMessage = 'Could not recognize answer. Try again.';
        }
        
        notifyListeners();
      },
      onListeningStarted: () {
        _isListening = true;
        _statusMessage = 'Listening...';
        notifyListeners();
      },
      onError: (error) {
        _isListening = false;
        _statusMessage = 'Error: $error';
        notifyListeners();
      },
    );
  }
  
  /// Stop listening.
  Future<void> stopListening() async {
    if (_isListening) {
      await _voiceService.stopListening();
      _isListening = false;
      _statusMessage = 'Stopped listening';
      notifyListeners();
    }
  }
  
  /// Speak the current question and options.
  Future<void> speakQuestion(String question, List<String> options) async {
    if (!_isVoiceAvailable || !_isVoiceEnabled) return;
    
    if (_isSpeaking) {
      await stopSpeaking();
      return;
    }
    
    _isSpeaking = true;
    _statusMessage = 'Reading question...';
    notifyListeners();
    
    await _voiceService.speakQuestion(question, options);
    
    _isSpeaking = false;
    _statusMessage = 'Question read. Tap microphone to answer.';
    notifyListeners();
  }
  
  /// Speak only the options.
  Future<void> speakOptions(List<String> options) async {
    if (!_isVoiceAvailable || !_isVoiceEnabled) return;
    
    if (_isSpeaking) {
      await stopSpeaking();
      return;
    }
    
    _isSpeaking = true;
    _statusMessage = 'Reading options...';
    notifyListeners();
    
    await _voiceService.speakOptions(options);
    
    _isSpeaking = false;
    _statusMessage = 'Options read. Tap microphone to answer.';
    notifyListeners();
  }
  
  /// Stop speaking.
  Future<void> stopSpeaking() async {
    if (_isSpeaking) {
      await _voiceService.stopSpeaking();
      _isSpeaking = false;
      _statusMessage = 'Stopped speaking';
      notifyListeners();
    }
  }
  
  /// Speak a confirmation message.
  Future<void> speakConfirmation(String message) async {
    if (!_isVoiceAvailable || !_isVoiceEnabled) return;
    
    await _voiceService.speak(message);
  }
  
  /// Toggle listening state.
  Future<void> toggleListening({
    required Function(String text) onResult,
    required Function(int selectedIndex) onAnswerSelected,
    required List<String> options,
  }) async {
    if (_isListening) {
      await stopListening();
    } else {
      await startListening(
        onResult: onResult,
        onAnswerSelected: onAnswerSelected,
        options: options,
      );
    }
  }
  
  /// Clean up resources.
  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }
  
  /// Get voice availability status.
  Future<bool> checkAvailability() async {
    _isVoiceAvailable = await _voiceService.checkVoiceSupport();
    notifyListeners();
    return _isVoiceAvailable;
  }
  
  /// Reset voice state.
  void reset() {
    _lastRecognizedText = '';
    _statusMessage = _isVoiceEnabled ? 'Voice mode enabled' : 'Voice mode disabled';
    notifyListeners();
  }
}