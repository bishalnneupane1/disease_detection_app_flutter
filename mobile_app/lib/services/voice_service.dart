import 'dart:async';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/foundation.dart';
import '../models/models.dart';

/// Service for text-to-speech functionality in Nepali and English
class VoiceService {
  static final VoiceService _instance = VoiceService._internal();
  factory VoiceService() => _instance;
  VoiceService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;
  bool _isSpeaking = false;
  Completer<bool>? _failure;
  String _currentLanguage = 'ne-NP'; // Default to Nepali

  // Nepali translations for common terms
  static const Map<String, String> _nepaliTranslations = {
    // Diseases
    'Late Blight': 'ढिलो झुल्का रोग',
    'Early Blight': 'चाँडो झुल्का रोग',
    'Powdery Mildew': 'धुलो फोका रोग',
    'Bacterial Wilt': 'ब्याक्टेरियल ओइलाउने रोग',
    'Leaf Mold': 'पात कुहिने रोग',
    'Rice Blast': 'धान को ब्लास्ट रोग',
    'Maize Rust': 'मकै को खिया रोग',
    'Healthy': 'स्वस्थ',

    // Crops
    'Tomato': 'गोलभेडा',
    'Potato': 'आलु',
    'Rice': 'धान',
    'Maize': 'मकै',
    'Apple': 'स्याउ',

    // Common phrases
    'Disease detected': 'रोग पत्ता लाग्यो',
    'Your plant is healthy': 'तपाईंको बिरुवा स्वस्थ छ',
    'Confidence': 'विश्वास',
    'Treatment': 'उपचार',
    'Apply': 'लगाउनुहोस्',
    'Spray': 'छर्कनुहोस्',
  };

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _flutterTts.setSharedInstance(true);
      await _flutterTts.awaitSpeakCompletion(true);

      // Check available languages
      List<dynamic> languages = await _flutterTts.getLanguages;
      debugPrint('Available TTS languages: $languages');

      // Try to set Nepali, fallback to Hindi then English
      if (languages.contains('ne-NP')) {
        await _flutterTts.setLanguage('ne-NP');
        _currentLanguage = 'ne-NP';
      } else if (languages.contains('hi-IN')) {
        await _flutterTts.setLanguage('hi-IN');
        _currentLanguage = 'hi-IN';
      } else {
        await _flutterTts.setLanguage('en-US');
        _currentLanguage = 'en-US';
      }

      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);

      _flutterTts.setStartHandler(() {
        _isSpeaking = true;
      });

      _flutterTts.setCompletionHandler(() {
        _isSpeaking = false;
      });

      _flutterTts.setErrorHandler((msg) {
        debugPrint('TTS Error: $msg');
        _isSpeaking = false;
        if (_failure?.isCompleted == false) _failure!.complete(false);
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint('Failed to initialize TTS: $e');
    }
  }

  /// Speak the diagnosis result in Nepali. Returns false if that failed, for
  /// example because the voice is not installed and there is no internet.
  Future<bool> speakDiagnosisResult({
    required String disease,
    required double confidence,
    required String crop,
    List<String>? treatments,
  }) async {
    await initialize();

    final confidencePercent = (confidence * 100).toInt();
    String text;

    if (_currentLanguage == 'ne-NP' || _currentLanguage == 'hi-IN') {
      // Nepali text
      final nepaliDisease = _nepaliTranslations[disease] ?? disease;
      final nepaliCrop = _nepaliTranslations[crop] ?? crop;

      if (disease.toLowerCase() == 'healthy') {
        text = 'तपाईंको $nepaliCrop स्वस्थ छ। कुनै रोग पाइएन।';
      } else if (disease == DiagnosisResult.inconclusiveLabel) {
        text = 'फोटोबाट रोग पक्का गर्न सकिएन। कृपया अर्को फोटो खिच्नुहोस्।';
      } else {
        text = '$nepaliCrop मा $nepaliDisease पाइयो। '
            'विश्वास स्तर $confidencePercent प्रतिशत।';

        if (treatments != null && treatments.isNotEmpty) {
          text += ' उपचारको लागि ${treatments.first} प्रयोग गर्नुहोस्।';
        }
        text += ' यो एउटा फोटोको अनुमान हो र गलत हुन सक्छ। '
            'औषधि छर्नु अघि कृषि कार्यालयमा सोध्नुहोस्।';
      }
    } else {
      // English fallback
      if (disease.toLowerCase() == 'healthy') {
        text = 'Your $crop plant is healthy. No disease detected.';
      } else if (disease == DiagnosisResult.inconclusiveLabel) {
        text = 'The photo did not give a clear result. Please take another.';
      } else {
        text = '$disease detected in $crop. '
            'Confidence level is $confidencePercent percent.';

        if (treatments != null && treatments.isNotEmpty) {
          text += ' Recommended treatment: ${treatments.first}.';
        }
        text += ' This is an estimate from one photo and can be wrong. '
            'Ask your local agricultural office before you spray.';
      }
    }

    return speak(text);
  }

  /// Speak custom text. Returns false if that failed.
  Future<bool> speak(String text) async {
    await initialize();

    if (_isSpeaking) {
      await stop();
    }

    // Android never answers the call when speaking fails, it only reports the
    // error, so wait for whichever comes first.
    final failure = _failure = Completer<bool>();
    final done =
        _flutterTts.speak(text).then((_) => true, onError: (_) => false);
    return Future.any([done, failure.future]);
  }

  /// Stop speaking
  Future<void> stop() async {
    await _flutterTts.stop();
    _isSpeaking = false;
  }

  /// Check if currently speaking
  bool get isSpeaking => _isSpeaking;

  /// Get current language
  String get currentLanguage => _currentLanguage;

  /// Set language
  Future<void> setLanguage(String languageCode) async {
    await _flutterTts.setLanguage(languageCode);
    _currentLanguage = languageCode;
  }

  /// Dispose
  Future<void> dispose() async {
    await _flutterTts.stop();
  }
}
