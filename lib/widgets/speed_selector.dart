import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/tts_state.dart';

/// A premium, kid-friendly speed selector widget.
/// Allows children or parents to adjust TTS reading speed in real-time.
///
/// **Performance Optimization Note:**
/// - Declared as a `ConsumerWidget` watching only [speechRateProvider].
/// - Tapping standard buttons updates only the speed provider, ensuring zero
///   unnecessary rebuilds of other elements on the screen (like the StoryCard).
class SpeedSelector extends ConsumerWidget {
  const SpeedSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentRate = ref.watch(speechRateProvider);
    final ttsState = ref.watch(ttsProvider);

    // Disable speed selection while speech is active to avoid mid-audio glitches
    final bool isSpeaking = ttsState == TtsPlayState.playing || ttsState == TtsPlayState.loading;

    final speeds = [
      {'label': '🐌 Slowest', 'rate': 0.25},
      {'label': '🐢 Slow', 'rate': 0.35},
      {'label': '👤 Normal', 'rate': 0.42},
      {'label': '🐇 Fast', 'rate': 0.54},
    ];

    return Opacity(
      opacity: isSpeaking ? 0.6 : 1.0,
      child: IgnorePointer(
        ignoring: isSpeaking,
        child: Column(
          children: [
            const Text(
              "Choose speech speed:",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF55676B),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFFB2EBF2),
                  width: 1.5,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: speeds.map((speed) {
                  final label = speed['label'] as String;
                  final rate = speed['rate'] as double;
                  final isSelected = currentRate == rate;

                  return GestureDetector(
                    onTap: () {
                      ref.read(speechRateProvider.notifier).state = rate;
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF00ACC1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: isSelected ? Colors.white : const Color(0xFF006064),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
