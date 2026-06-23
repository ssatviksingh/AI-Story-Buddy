import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/ui_state.dart';
import '../state/tts_state.dart';

/// A widget that lets the user choose the language and voice preset for the story buddy.
class VoiceLanguageSelector extends ConsumerWidget {
  const VoiceLanguageSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.watch(languageProvider);
    final selectedVoice = ref.watch(voicePresetProvider);
    final ttsState = ref.watch(ttsProvider);

    final bool isSpeaking = ttsState == TtsPlayState.playing || ttsState == TtsPlayState.loading;

    final voiceOptions = [
      {'preset': VoicePreset.femalePlayful, 'label': '👧 F1 (Playful)', 'color': const Color(0xFFF06292)},
      {'preset': VoicePreset.femaleGentle, 'label': '👧 F2 (Gentle)', 'color': const Color(0xFFBA68C8)},
      {'preset': VoicePreset.femaleSweet, 'label': '👧 F3 (Sweet)', 'color': const Color(0xFFFF8A80)},
      {'preset': VoicePreset.maleFriendly, 'label': '👦 M1 (Friendly)', 'color': const Color(0xFF4FC3F7)},
      {'preset': VoicePreset.maleWarm, 'label': '👦 M2 (Warm)', 'color': const Color(0xFFAED581)},
      {'preset': VoicePreset.maleSoft, 'label': '👦 M3 (Soft)', 'color': const Color(0xFFFFD54F)},
    ];

    return Opacity(
      opacity: isSpeaking ? 0.6 : 1.0,
      child: IgnorePointer(
        ignoring: isSpeaking,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Language Toggle Row
            const Text(
              "Choose language:",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF55676B),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LanguageButton(
                  label: "English",
                  isSelected: selectedLanguage == AppLanguage.english,
                  onTap: () {
                    ref.read(languageProvider.notifier).state = AppLanguage.english;
                  },
                ),
                const SizedBox(width: 12),
                _LanguageButton(
                  label: "हिंदी (Hindi)",
                  isSelected: selectedLanguage == AppLanguage.hindi,
                  onTap: () {
                    ref.read(languageProvider.notifier).state = AppLanguage.hindi;
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 2. Voice Selection Grid
            const Text(
              "Choose buddy voice (3 Female / 3 Male):",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF55676B),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: voiceOptions.map((opt) {
                final preset = opt['preset'] as VoicePreset;
                final label = opt['label'] as String;
                final baseColor = opt['color'] as Color;
                final isSelected = selectedVoice == preset;

                return GestureDetector(
                  onTap: () {
                    ref.read(voicePresetProvider.notifier).state = preset;
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? baseColor : Colors.white.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected ? baseColor.withValues(alpha: 0.8) : const Color(0xFFCFD8DC),
                        width: 2.0,
                      ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: baseColor.withValues(alpha: 0.3),
                                blurRadius: 8,
                                spreadRadius: 1,
                                offset: const Offset(0, 3),
                              )
                            ]
                          : [],
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: isSelected ? Colors.white : const Color(0xFF37474F),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LanguageButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF6A1B9A) : Colors.white.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF6A1B9A) : const Color(0xFFB2EBF2),
            width: 2.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF6A1B9A).withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  )
                ]
              : [],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: isSelected ? Colors.white : const Color(0xFF6A1B9A),
          ),
        ),
      ),
    );
  }
}
