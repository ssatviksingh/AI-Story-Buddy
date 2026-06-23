import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/tts_state.dart';
import '../state/ui_state.dart';

/// A button that controls TTS playback (Speak / Pause / Resume / Stop).
///
/// **Performance Optimization Note:**
/// - Declared as a `ConsumerWidget` that watches only the [ttsProvider] and [languageProvider].
/// - Rebuilding the button when audio state changes does NOT trigger rebuilds of the parent screen.
class ReadMeButton extends ConsumerWidget {
  final String storyText;

  const ReadMeButton({
    super.key,
    required this.storyText,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint("Building ReadMeButton (scoped to ttsProvider)");

    final ttsState = ref.watch(ttsProvider);
    final ttsNotifier = ref.read(ttsProvider.notifier);
    final selectedLanguage = ref.watch(languageProvider);
    final isHindi = selectedLanguage == AppLanguage.hindi;

    final bool isLoading = ttsState == TtsPlayState.loading;
    final bool isPlaying = ttsState == TtsPlayState.playing;
    final bool isPaused = ttsState == TtsPlayState.paused;
    final bool isError = ttsState == TtsPlayState.error;

    // Show dual controls (Pause/Resume + Stop) when speaking or paused
    if (isPlaying || isPaused) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // 1. Pause/Resume Button
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isPlaying ? const Color(0xFFFBC02D) : const Color(0xFF43A047), // Yellow/Green
                elevation: 5,
                shadowColor: (isPlaying ? const Color(0xFFFBC02D) : const Color(0xFF43A047)).withValues(alpha: 0.4),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              onPressed: () {
                if (isPlaying) {
                  ttsNotifier.pause();
                } else {
                  final rate = ref.read(speechRateProvider);
                  final language = ref.read(languageProvider);
                  final preset = ref.read(voicePresetProvider);
                  ttsNotifier.speak(
                    storyText,
                    language: language,
                    preset: preset,
                    speechRate: rate,
                  );
                }
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isPlaying
                        ? (isHindi ? "विराम दें" : "Pause")
                        : (isHindi ? "आगे सुनें" : "Resume"),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          // 2. Stop Button
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 54,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFEF5350), // Coral Red
                elevation: 5,
                shadowColor: const Color(0xFFEF5350).withValues(alpha: 0.4),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              onPressed: () {
                ttsNotifier.stop();
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.stop_rounded, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  Text(
                    isHindi ? "बंद करें" : "Stop Story",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    // Show single button when idle, loading or error
    Color buttonColor;
    Widget buttonContent;

    if (isLoading) {
      buttonColor = const Color(0xFF80DEEA); // Light pastel cyan
      buttonContent = const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      );
    } else {
      buttonColor = const Color(0xFF00ACC1); // Friendly deep cyan
      buttonContent = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isError ? Icons.refresh_rounded : Icons.play_arrow_rounded,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(width: 8),
          Text(
            isError
                ? (isHindi ? "फिर से प्रयास करें" : "Try Again")
                : (isHindi ? "कहानी सुनें" : "Read Me a Story"),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 54,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          elevation: isLoading ? 2 : 5,
          shadowColor: buttonColor.withValues(alpha: 0.4),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        onPressed: isLoading
            ? null
            : () {
                final rate = ref.read(speechRateProvider);
                final language = ref.read(languageProvider);
                final preset = ref.read(voicePresetProvider);
                ttsNotifier.speak(
                  storyText,
                  language: language,
                  preset: preset,
                  speechRate: rate,
                );
              },
        child: buttonContent,
      ),
    );
  }
}
