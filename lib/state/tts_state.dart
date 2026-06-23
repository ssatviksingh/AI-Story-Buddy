import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'ui_state.dart';

/// Explicit states for TTS playback.
enum TtsPlayState {
  /// App is ready to read the story.
  idle,

  /// TTS engine is initializing/spinning up.
  loading,

  /// TTS is currently speaking the text.
  playing,

  /// Speech is paused.
  paused,

  /// Speech successfully completed.
  completed,

  /// Error occurred while speaking or timeout reached.
  error,
}

/// StateNotifier that handles text-to-speech engine states and lifecycles.
class TtsStateNotifier extends StateNotifier<TtsPlayState> {
  final FlutterTts _flutterTts = FlutterTts();
  Timer? _timeoutTimer;
  List<Map<String, dynamic>> _voices = [];
  int _pausedOffset = 0;
  int _currentAbsoluteOffset = 0;

  TtsStateNotifier() : super(TtsPlayState.idle) {
    _initTts();
    _loadAvailableVoices();
  }

  /// Queries all voices from the native TTS engine and caches them.
  Future<void> _loadAvailableVoices() async {
    try {
      final List<dynamic>? rawVoices = await _flutterTts.getVoices;
      if (rawVoices != null) {
        _voices = rawVoices.map<Map<String, dynamic>>((v) {
          return Map<String, dynamic>.from(v as Map);
        }).toList();
        debugPrint("Loaded ${_voices.length} native TTS voices successfully.");
      }
    } catch (e) {
      debugPrint("Error loading native TTS voices: $e");
    }
  }

  /// Registers native platform handlers for TTS progress events.
  void _initTts() {
    _flutterTts.setStartHandler(() {
      // The speech started successfully; cancel the initial loading timeout.
      _cancelTimeout();
      state = TtsPlayState.playing;
    });

    _flutterTts.setCompletionHandler(() {
      _cancelTimeout();
      if (state != TtsPlayState.paused) {
        _pausedOffset = 0;
        _currentAbsoluteOffset = 0;
        state = TtsPlayState.completed;
      }
    });

    _flutterTts.setErrorHandler((message) {
      _cancelTimeout();
      state = TtsPlayState.error;
    });

    _flutterTts.setCancelHandler(() {
      _cancelTimeout();
      if (state != TtsPlayState.paused) {
        _pausedOffset = 0;
        _currentAbsoluteOffset = 0;
        state = TtsPlayState.idle;
      }
    });

    _flutterTts.setProgressHandler((String text, int start, int end, String word) {
      _currentAbsoluteOffset = _pausedOffset + start;
    });
  }

  /// Triggers TTS engine to speak the provided [text].
  /// Incorporates a 10s fallback timer to avoid hanging in 'loading' or 'playing' state
  /// if native channels fail to respond.
  Future<void> speak(
    String text, {
    required AppLanguage language,
    required VoicePreset preset,
    required double speechRate,
  }) async {
    // Prevent double-activation if already active
    if (state == TtsPlayState.playing || state == TtsPlayState.loading) {
      return;
    }

    final isResume = state == TtsPlayState.paused;
    if (!isResume) {
      _pausedOffset = 0;
      _currentAbsoluteOffset = 0;
    }

    state = TtsPlayState.loading;
    _startTimeout();

    try {
      final String textToSpeak = (isResume && _pausedOffset < text.length)
          ? text.substring(_pausedOffset)
          : text;

      // 1. Determine locale code
      final String localeCode = language == AppLanguage.english ? "en-IN" : "hi-IN";
      final langResult = await _flutterTts.setLanguage(localeCode);

      // 2. Select native voice matching locale
      // Try to find cached voices matching the language prefix
      final langVoices = _voices.where((v) {
        final String loc = v['locale']?.toString().toLowerCase().replaceAll('_', '-') ?? '';
        final String target = localeCode.toLowerCase();
        return loc == target || loc.startsWith('$target-');
      }).toList();

      // Sort alphabetically for consistency
      langVoices.sort((a, b) => (a['name']?.toString() ?? '').compareTo(b['name']?.toString() ?? ''));

      Map<String, dynamic>? selectedVoice;
      double pitch = 1.0;
      double speedModifier = 1.0;

      // Map presets to pitch and search index/keywords
      switch (preset) {
        case VoicePreset.femalePlayful:
          pitch = 1.35;
          speedModifier = 0.9;
          selectedVoice = _findVoice(langVoices, genderKeyword: 'female', index: 0);
          break;
        case VoicePreset.femaleGentle:
          pitch = 1.15;
          speedModifier = 0.8;
          selectedVoice = _findVoice(langVoices, genderKeyword: 'female', index: 1);
          break;
        case VoicePreset.femaleSweet:
          pitch = 1.45;
          speedModifier = 0.75;
          selectedVoice = _findVoice(langVoices, genderKeyword: 'female', index: 2);
          break;
        case VoicePreset.maleFriendly:
          pitch = 0.95;
          speedModifier = 0.9;
          selectedVoice = _findVoice(langVoices, genderKeyword: 'male', index: 0);
          break;
        case VoicePreset.maleWarm:
          pitch = 0.85;
          speedModifier = 0.8;
          selectedVoice = _findVoice(langVoices, genderKeyword: 'male', index: 1);
          break;
        case VoicePreset.maleSoft:
          pitch = 1.05;
          speedModifier = 0.75;
          selectedVoice = _findVoice(langVoices, genderKeyword: 'male', index: 2);
          break;
      }

      if (selectedVoice != null) {
        await _flutterTts.setVoice(Map<String, String>.from(selectedVoice));
      }

      // 3. Set pitch and speed rate
      final finalRate = speechRate * speedModifier;
      await _flutterTts.setPitch(pitch);
      await _flutterTts.setSpeechRate(finalRate);

      debugPrint("TTS Config: lang=$localeCode ($langResult), voice=${selectedVoice?['name'] ?? 'default'}, pitch=$pitch, rate=$finalRate");

      final result = await _flutterTts.speak(textToSpeak);
      if (result != 1) {
        // Native method call returned failure
        _cancelTimeout();
        state = TtsPlayState.error;
      } else {
        // Transition to playing immediately to prevent being stuck in loading state 
        // if the native platform onStart handler callback is missed or delayed.
        _cancelTimeout();
        state = TtsPlayState.playing;
      }
    } catch (e) {
      _cancelTimeout();
      state = TtsPlayState.error;
    }
  }

  /// Helper to filter voices matching locale by checking voice name keywords.
  Map<String, dynamic>? _findVoice(List<Map<String, dynamic>> voices, {required String genderKeyword, required int index}) {
    if (voices.isEmpty) return null;

    // Filter by name (e.g. Google's female/male indicator keywords)
    final filtered = voices.where((v) {
      final name = v['name']?.toString().toLowerCase() ?? '';
      return name.contains(genderKeyword);
    }).toList();

    if (filtered.length > index) {
      return filtered[index];
    } else if (filtered.isNotEmpty) {
      return filtered[index % filtered.length];
    }

    // modulo fallback across all locale voices to distribute options
    if (voices.length > index) {
      return voices[index];
    } else {
      return voices[index % voices.length];
    }
  }

  /// Stops current speech execution.
  Future<void> stop() async {
    _cancelTimeout();
    await _flutterTts.stop();
    _pausedOffset = 0;
    _currentAbsoluteOffset = 0;
    state = TtsPlayState.idle;
  }

  /// Pauses current speech execution.
  Future<void> pause() async {
    _cancelTimeout();
    _pausedOffset = _currentAbsoluteOffset;
    state = TtsPlayState.paused;
    await _flutterTts.pause();
    debugPrint("TTS Paused at absolute offset: $_pausedOffset");
  }

  /// Fallback timeout (10 seconds) to shift to [TtsPlayState.error]
  /// if native platform audio driver gets locked up.
  void _startTimeout() {
    _cancelTimeout();
    _timeoutTimer = Timer(const Duration(seconds: 10), () {
      if (state == TtsPlayState.loading || state == TtsPlayState.playing) {
        _flutterTts.stop();
        state = TtsPlayState.error;
      }
    });
  }

  void _cancelTimeout() {
    _timeoutTimer?.cancel();
    _timeoutTimer = null;
  }

  @override
  void dispose() {
    _cancelTimeout();
    _flutterTts.stop();
    super.dispose();
  }
}

/// Provider exposing the [TtsStateNotifier] and its state.
final ttsProvider = StateNotifierProvider<TtsStateNotifier, TtsPlayState>((ref) {
  return TtsStateNotifier();
});

/// Provider managing the user-selected speech speed rate.
/// Defaults to 0.48, which corresponds to the "Normal" speed option.
final speechRateProvider = StateProvider<double>((ref) {
  return 0.48;
});
