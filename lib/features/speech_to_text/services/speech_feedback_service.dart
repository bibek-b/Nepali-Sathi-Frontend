import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

class SpeechFeedbackService {
  final FlutterTts _tts = FlutterTts();

  bool _languageConfigured = false;
  bool _isDisposed = false;

  Future<bool>? _prepareFuture;
  Completer<bool>? _webSpeechCompleter;

  SpeechFeedbackService() {
    if (kIsWeb) {
      _tts.setCompletionHandler(() => _finishWebSpeech(true));

      _tts.setCancelHandler(() => _finishWebSpeech(false));

      _tts.setErrorHandler((message) {
        _finishWebSpeech(false);
      });
    }
  }

  void _finishWebSpeech(bool result) {
    final completer = _webSpeechCompleter;
    _webSpeechCompleter = null;

    if (completer != null && !completer.isCompleted) {
      completer.complete(result);
    }
  }

  Future<bool> _prepareNepaliVoice() {
    if (_languageConfigured) return Future.value(true);

    return _prepareFuture ??= _initializeNepaliVoice().whenComplete(() {
      _prepareFuture = null;
    });
  }

  Future<bool> _initializeNepaliVoice() async {
    try {
      // This setting is only available on native iOS.
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await _tts.setSharedInstance(true);
      }

      String? nepaliLocale;
      String? fallbackLocale;
      List<dynamic> availableLanguages = [];

      // Browser voices may load asynchronously.
      final attempts = kIsWeb ? 8 : 1;

      for (var attempt = 0; attempt < attempts; attempt++) {
        final result = await _tts.getLanguages;

        if (result is List) {
          availableLanguages = result;
        }

        for (final language in availableLanguages) {
          if (language is! String) continue;

          final normalized = language
              .replaceAll('_', '-')
              .toLowerCase();

          if (normalized == 'ne-np') {
            nepaliLocale = language;
            break;
          }

          if (fallbackLocale == null &&
              (normalized == 'ne' || normalized.startsWith('ne-'))) {
            fallbackLocale = language;
          }
        }

        if (nepaliLocale != null || fallbackLocale != null) break;

        if (kIsWeb && attempt < attempts - 1) {
          await Future.delayed(const Duration(milliseconds: 250));
        }
      }

      nepaliLocale ??= fallbackLocale;


      if (nepaliLocale == null) {
        return false;
      }


      await _tts.setLanguage(nepaliLocale);
      await _tts.setSpeechRate(0.42);
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);

      // Web completion is handled through event callbacks.
      await _tts.awaitSpeakCompletion(!kIsWeb);

      _languageConfigured = true;
      return true;
    } catch (e, stackTrace) {
      return false;
    }
  }

  Future<bool> speakNepali(String text) async {
    if (_isDisposed || text.trim().isEmpty) return false;

    try {
      final available = await _prepareNepaliVoice();

      if (!available || _isDisposed) return false;

      await stop();

      if (kIsWeb) {
        final completer = Completer<bool>();
        _webSpeechCompleter = completer;

        await _tts.speak(text);

        return completer.future.timeout(
          const Duration(minutes: 3),
          onTimeout: () {
            if (identical(_webSpeechCompleter, completer)) {
              _webSpeechCompleter = null;
              unawaited(_tts.stop());
            }

            return false;
          },
        );
      }

      final result = await _tts.speak(text);
      return result == 1;
    } catch (e, stackTrace) {
      _finishWebSpeech(false);
      return false;
    }
  }

  Future<void> stop() async {
    if (kIsWeb) {
      _finishWebSpeech(false);
    }

    try {
      await _tts.stop();
    } catch (_) {
      // Ignore platform stop failures.
    }
  }

  Future<void> dispose() async {
    _isDisposed = true;
    await stop();
  }
}