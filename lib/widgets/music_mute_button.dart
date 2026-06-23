import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/ui_state.dart';

/// A button that toggles background music on / off.
class MusicMuteButton extends ConsumerWidget {
  const MusicMuteButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMuted = ref.watch(musicMutedProvider);

    return InkWell(
      onTap: () {
        ref.read(musicMutedProvider.notifier).state = !isMuted;
      },
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isMuted ? Colors.white.withValues(alpha: 0.5) : const Color(0xFFE0F2F1),
          shape: BoxShape.circle,
          border: Border.all(
            color: isMuted ? Colors.grey.shade300 : const Color(0xFF26C6DA),
            width: 1.5,
          ),
        ),
        child: Icon(
          isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          color: isMuted ? Colors.grey.shade600 : const Color(0xFF00838F),
          size: 22,
        ),
      ),
    );
  }
}
