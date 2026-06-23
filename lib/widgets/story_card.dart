import 'package:flutter/material.dart';

/// A card widget that displays the story text.
///
/// **Performance Optimization Note:**
/// - Declared with a `const` constructor and zero Riverpod watches.
/// - This prevents it from rebuilding during audio state transitions (e.g. speaking)
///   or quiz interaction events (e.g. wrong answer shaking, correct selection),
///   saving CPU cycles on mid-range Android devices.
class StoryCard extends StatelessWidget {
  final String text;
  final String title;
  final String emoji;

  const StoryCard({
    super.key,
    required this.text,
    required this.title,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    // Debug print helper to verify scoping during developer profiling
    // Scoped here to avoid rebuilding the story card on quiz state changes
    debugPrint("Building StoryCard (const-optimized)");

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFB2EBF2), // light cyan border
          width: 2.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.teal.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // A cute ribbon/tag for the story
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F7FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "📖 $emoji $title",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF00838F),
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            text,
            style: const TextStyle(
              fontSize: 18,
              height: 1.6,
              fontWeight: FontWeight.w500,
              color: Color(0xFF263238), // dark slate
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
