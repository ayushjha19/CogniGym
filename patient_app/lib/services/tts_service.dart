import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class TTSService {
  static final TTSService _instance = TTSService._internal();
  factory TTSService() => _instance;
  TTSService._internal();

  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  bool isSpeaking = false;

  Future<void> init() async {
    if (_isInitialized) return;
    try {
      _flutterTts = FlutterTts();
      // Elderly-friendly speech settings: clear, slightly slower pacing
      await _flutterTts?.setLanguage("hi-IN");
      await _flutterTts?.setSpeechRate(0.42); // Calming slower rate
      await _flutterTts?.setVolume(1.0);
      await _flutterTts?.setPitch(1.0);

      _flutterTts?.setStartHandler(() {
        isSpeaking = true;
      });

      _flutterTts?.setCompletionHandler(() {
        isSpeaking = false;
      });

      _flutterTts?.setErrorHandler((msg) {
        isSpeaking = false;
        debugPrint("TTS Error: $msg");
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint("TTS init failed (e.g. running in mock environment): $e");
    }
  }

  Future<void> speak(String text, {String? language}) async {
    if (!_isInitialized) await init();
    try {
      if (language != null) {
        await _flutterTts?.setLanguage(language);
      }
      await stop();
      await _flutterTts?.speak(text);
      debugPrint("[TTS Ambient Audio]: $text");
    } catch (e) {
      debugPrint("[TTS Fallback]: $text");
    }
  }

  Future<void> stop() async {
    try {
      await _flutterTts?.stop();
      isSpeaking = false;
    } catch (_) {}
  }
}
