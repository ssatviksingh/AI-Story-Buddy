import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'tts_state.dart';
import 'quiz_state.dart';
import '../models/story.dart';

/// Supported story languages.
enum AppLanguage { english, hindi }

/// Configured voice presets for the story buddy.
enum VoicePreset {
  femalePlayful,
  femaleGentle,
  femaleSweet,
  maleFriendly,
  maleWarm,
  maleSoft
}

/// Provider managing the selected app language.
final languageProvider = StateProvider<AppLanguage>((ref) => AppLanguage.english);

/// Provider managing the selected story.
final selectedStoryProvider = StateProvider<Story>((ref) => storiesList.first);

/// Provider managing the selected voice preset.
final voicePresetProvider = StateProvider<VoicePreset>((ref) => VoicePreset.femalePlayful);

/// Provider managing the background music muted state.
final musicMutedProvider = StateProvider<bool>((ref) => false);

/// Provider tracking whether the kid has completed the opening splash intro animation.
final introSeenProvider = StateProvider<bool>((ref) => false);

/// Available facial expressions for the AI Buddy character.
enum BuddyExpression {
  /// Face is relaxed, blinking occasionally.
  idle,

  /// Mouth animates open/close to simulate speaking during TTS playback.
  talking,

  /// Eyes look joyful and mouth smiles widely after correct answer.
  happy,

  /// One eye winks cheeky smile.
  wink,

  /// Playful tongue sticks out.
  tongue,

  /// Huge eyes and round surprised mouth.
  surprised,

  /// Cross eyes and squiggly wobbly mouth.
  dizzy,

  /// Closed eyes and yawning mouth with zZ indicator.
  sleepy,

  /// Sunglasses and cool smug smirk.
  cool,

  /// Giggly squinted eyes and cute smile.
  giggle,

  /// Heart-shaped eyes and happy smile.
  love,

  /// Star-shaped eyes and wide open smile.
  starry,

  /// Asymmetric goofy eyes and crooked open grin.
  silly,

  /// Open laughing mouth showing tongue and sparkling stars in eyes.
  excited,

  /// Confident smile and satisfied closed eyes.
  proud,
}

/// Derived Riverpod provider that determines the AI Buddy's expression.
/// It dynamically computes the expression based on the current speech (TTS) and quiz progress:
/// - If the quiz is answered correctly: Expression becomes [BuddyExpression.happy].
/// - If the TTS is currently speaking: Expression becomes [BuddyExpression.talking].
/// - Otherwise: Expression defaults to [BuddyExpression.idle].
///
/// **Performance Optimization Note:**
/// By using a simple derived Provider rather than another StateNotifier, we keep state
/// synchronous, atomic, and reduce garbage collection overhead on low-end devices.
final buddyExpressionProvider = Provider<BuddyExpression>((ref) {
  final ttsPlayState = ref.watch(ttsProvider);
  final quizState = ref.watch(quizProvider);

  if (quizState.isCorrect == true) {
    return BuddyExpression.happy;
  } else if (ttsPlayState == TtsPlayState.playing) {
    return BuddyExpression.talking;
  } else {
    return BuddyExpression.idle;
  }
});
