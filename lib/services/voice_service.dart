import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

/// Centralized voice service handling Text-To-Speech (TTS) and Speech-To-Text (STT)
/// for bilingual English and Kannada accessibility.
class VoiceService {
  VoiceService._() {
    _tts.setCompletionHandler(() => _isSpeaking = false);
    _tts.setErrorHandler((_) => _isSpeaking = false);
    _tts.setCancelHandler(() => _isSpeaking = false);
  }
  static final VoiceService instance = VoiceService._();

  final FlutterTts _tts = FlutterTts();
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _isSpeechInitialized = false;
  bool _isSpeaking = false;
  bool _isListening = false;

  bool get isSpeaking => _isSpeaking;
  bool get isListening => _isListening;

  /// Speaks text aloud in the requested language ('kn' or 'en').
  Future<bool> speak(
    String text, {
    required String language,
    void Function(String)? onMissingVoice,
  }) async {
    if (text.trim().isEmpty) return false;

    try {
      await stopSpeaking();
      _isSpeaking = true;

      final targetLang = language == 'kn' ? 'kn' : 'en';
      final voices = await _loadVoicesWithRetry();
      final matching = voices.where((voice) {
        final locale = voice['locale']!.replaceAll('_', '-').toLowerCase();
        return locale == targetLang || locale.startsWith('$targetLang-');
      }).toList();

      if (matching.isNotEmpty) {
        matching.sort((a, b) {
          final aIndia = a['locale']!.toLowerCase().contains('in') ? 1 : 0;
          final bIndia = b['locale']!.toLowerCase().contains('in') ? 1 : 0;
          return bIndia.compareTo(aIndia);
        });
        await _tts.setVoice(matching.first);
        await _tts.setLanguage(matching.first['locale']!.replaceAll('_', '-'));
      } else {
        final locale = targetLang == 'kn' ? 'kn-IN' : 'en-IN';
        // Some native engines can speak a language even when they do not
        // expose its voice in getVoices. Ask the engine directly as a fallback.
        if (targetLang == 'kn') {
          final canCheckLanguage =
              kIsWeb ||
              defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS;
          if (!canCheckLanguage ||
              await _tts.isLanguageAvailable(locale) != true) {
            _isSpeaking = false;
            if (onMissingVoice != null) {
              onMissingVoice(_missingKannadaVoiceMessage());
            }
            return false;
          }
        }
        final result = await _tts.setLanguage(locale);
        if (result == 0) {
          _isSpeaking = false;
          if (targetLang == 'kn' && onMissingVoice != null) {
            onMissingVoice(_missingKannadaVoiceMessage());
          }
          return false;
        }
      }

      await _tts.setSpeechRate(targetLang == 'kn' ? 0.4 : 0.45);
      await _tts.setPitch(1.0);
      final result = await _tts.speak(text);
      final started = result == 1 || result == true;
      if (!started) _isSpeaking = false;
      return started;
    } catch (_) {
      _isSpeaking = false;
      if (language == 'kn' && onMissingVoice != null) {
        onMissingVoice(_missingKannadaVoiceMessage());
      }
      return false;
    }
  }

  Future<List<Map<String, String>>> _loadVoicesWithRetry() async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final rawVoices = await _tts.getVoices;
      if (rawVoices is List) {
        final voices = rawVoices
            .whereType<Map>()
            .map(
              (voice) => <String, String>{
                'name': voice['name']?.toString() ?? '',
                'locale': voice['locale']?.toString() ?? '',
              },
            )
            .where(
              (voice) =>
                  voice['name']!.isNotEmpty && voice['locale']!.isNotEmpty,
            )
            .toList();
        if (voices.isNotEmpty) return voices;
      }
      await Future<void>.delayed(const Duration(milliseconds: 250));
    }
    return const [];
  }

  String _missingKannadaVoiceMessage() {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'Kannada voice is not available yet. On Android, open Settings > Accessibility > Text-to-speech output, choose your speech engine, and install Kannada voice data. Return to FormSaathi and try again.';
    }
    return 'No Kannada voice was found in this browser or device. Install a Kannada speech voice in your device speech settings, reopen the app, and try again. Voice availability depends on the speech engine.';
  }

  /// Stops any active TTS output.
  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
      _isSpeaking = false;
    } catch (_) {}
  }

  /// Starts speech-to-text listening in Kannada or English.
  Future<bool> startListening({
    required void Function(String recognizedWords) onResult,
    required String language,
    void Function(bool isListening)? onListeningState,
    void Function(String error)? onError,
  }) async {
    try {
      if (_speech.isListening) {
        await stopListening();
        return false;
      }

      if (!_isSpeechInitialized) {
        _isSpeechInitialized = await _speech.initialize(
          onStatus: (status) {
            _isListening = status == 'listening';
            if (onListeningState != null) onListeningState(_isListening);
          },
          onError: (val) {
            _isListening = false;
            if (onListeningState != null) onListeningState(false);
            if (onError != null) onError(val.errorMsg);
          },
        );
      }

      if (!_isSpeechInitialized) {
        if (onError != null) {
          onError('Microphone permission or speech recognition unavailable.');
        }
        return false;
      }

      final localeId = language == 'kn' ? 'kn_IN' : 'en_IN';

      await _speech.listen(
        onResult: (result) {
          if (result.recognizedWords.isNotEmpty) {
            onResult(result.recognizedWords);
          }
        },
        listenOptions: stt.SpeechListenOptions(
          localeId: localeId,
          cancelOnError: true,
        ),
      );

      _isListening = true;
      if (onListeningState != null) onListeningState(true);
      return true;
    } catch (e) {
      _isListening = false;
      if (onListeningState != null) onListeningState(false);
      if (onError != null) onError(e.toString());
      return false;
    }
  }

  /// Stops speech-to-text listening.
  Future<void> stopListening() async {
    try {
      if (_speech.isListening) {
        await _speech.stop();
      }
      _isListening = false;
    } catch (_) {}
  }

  /// Disposes audio resources safely.
  void dispose() {
    try {
      _speech.cancel();
      _tts.stop();
    } catch (_) {}
  }
}
