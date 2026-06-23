import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/story.dart';
import '../state/tts_state.dart';
import '../state/ui_state.dart';
import '../state/quiz_state.dart';
import '../widgets/buddy_avatar.dart';
import '../widgets/readme_button.dart';
import '../widgets/story_card.dart';
import '../widgets/quiz_card.dart';
import '../widgets/speed_selector.dart';
import '../widgets/voice_language_selector.dart';
import '../widgets/intro_splash.dart';
import '../services/music_service.dart';

/// The single primary screen of the AI Story Buddy feature.
class StoryBuddyScreen extends ConsumerWidget {
  const StoryBuddyScreen({super.key});

  void _showStorySelector(BuildContext context, WidgetRef ref) {
    final selectedLanguage = ref.read(languageProvider);
    final isHindi = selectedLanguage == AppLanguage.hindi;
    final currentStory = ref.read(selectedStoryProvider);

    // Dynamic gradient backgrounds for story tiles
    final List<List<Color>> cardGradients = [
      [const Color(0xFFE0F7FA), const Color(0xFFB2EBF2)], // Pip: soft cyan
      [const Color(0xFFFFF8E1), const Color(0xFFFFECB3)], // Sammy: warm peach
      [const Color(0xFFF3E5F5), const Color(0xFFE1BEE7)], // Bella: lavender
      [const Color(0xFFFFF3E0), const Color(0xFFFFE0B2)], // Leo: soft orange
      [const Color(0xFFE8EAF6), const Color(0xFFC5CAE9)], // Oliver: indigo/lilac
      [const Color(0xFFE1F5FE), const Color(0xFFB3E5FC)], // Penny: cool ice blue
      [const Color(0xFFFCE4EC), const Color(0xFFF8BBD0)], // Cleo: warm pink
      [const Color(0xFFE8F5E9), const Color(0xFFC8E6C9)], // Toby: fresh green
      [const Color(0xFFFFEBEE), const Color(0xFFFFCDD2)], // Sparky: sunset red
      [const Color(0xFFF9FBE7), const Color(0xFFF0F4C3)], // Mimi: lime green
    ];

    final List<Color> themeColors = [
      const Color(0xFF00838F), // Pip: cyan
      const Color(0xFFEF6C00), // Sammy: warm amber
      const Color(0xFF6A1B9A), // Bella: purple
      const Color(0xFFE65100), // Leo: orange
      const Color(0xFF283593), // Oliver: indigo
      const Color(0xFF0277BD), // Penny: light blue
      const Color(0xFFC2185B), // Cleo: pink
      const Color(0xFF2E7D32), // Toby: green
      const Color(0xFFC62828), // Sparky: red
      const Color(0xFF558B2F), // Mimi: lime
    ];

    String getStoryTag(String id, bool isHindi) {
      switch (id) {
        case 'pip_robot':
          return isHindi ? "रोबोट 🤖" : "Robot Pick 🤖";
        case 'sammy_squirrel':
          return isHindi ? "वन मस्ती 🐿️" : "Forest Fun 🐿️";
        case 'bella_butterfly':
          return isHindi ? "सुंदर पंख 🦋" : "Butterfly Wings 🦋";
        case 'leo_cub':
          return isHindi ? "बहादुर शेर 🦁" : "Brave Leo 🦁";
        case 'oliver_owl':
          return isHindi ? "बुद्धिमान उल्लू 🦉" : "Wise Oliver 🦉";
        case 'penny_penguin':
          return isHindi ? "बर्फीला मज़ा 🐧" : "Ice Slide 🐧";
        case 'cleo_cat':
          return isHindi ? "आलसी बिल्ली 🐱" : "Warm Cozy 🐱";
        case 'toby_turtle':
          return isHindi ? "तारा चमक 🐢" : "Star Shell 🐢";
        case 'sparky_dragon':
          return isHindi ? "ड्रैगन आग 🐉" : "Dragon Spark 🐉";
        case 'mimi_monkey':
          return isHindi ? "केला पार्टी 🐵" : "Banana Party 🐵";
        default:
          return isHindi ? "जादुई कहानी ✨" : "Magic Tale ✨";
      }
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.4),
      isScrollControlled: true,
      builder: (context) {
        String searchQuery = '';

        return StatefulBuilder(
          builder: (context, setState) {
            final filteredStories = storiesList.where((story) {
              final title = isHindi ? story.titleHindi : story.titleEnglish;
              final desc = isHindi ? story.textHindi : story.textEnglish;
              final query = searchQuery.toLowerCase().trim();
              if (query.isEmpty) return true;
              return title.toLowerCase().contains(query) ||
                  desc.toLowerCase().contains(query) ||
                  story.emoji.contains(query);
            }).toList();

            return ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.95),
                        const Color(0xFFF9F5FC).withValues(alpha: 0.90),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.6),
                      width: 2.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF6A1B9A).withValues(alpha: 0.08),
                        blurRadius: 24,
                        offset: const Offset(0, -8),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.only(
                    top: 12,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 30,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Cute handle indicator
                      Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.purple.shade100,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      const SizedBox(height: 18),
                      // Magical cloud-like Title Banner
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3E5F5),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFE1BEE7),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text("✨", style: TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Text(
                              isHindi ? "कहानियों का पिटारा 📖" : "Magical Stories 📖",
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Color(0xFF6A1B9A), // Kid friendly deep purple
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text("🌟", style: TextStyle(fontSize: 18)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isHindi
                            ? "सुनने के लिए एक रोमांचक कहानी चुनें!"
                            : "Pick an exciting story to listen to!",
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.purple.shade700,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Magical search field
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextField(
                          onChanged: (val) {
                            setState(() {
                              searchQuery = val;
                            });
                          },
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF37474F),
                          ),
                          decoration: InputDecoration(
                            hintText: isHindi ? "जादुई कहानी खोजें... 🔍" : "Search a magic tale... 🔍",
                            hintStyle: TextStyle(
                              color: Colors.purple.shade200,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF9C27B0)),
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.8),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: Color(0xFFE1BEE7), width: 1.5),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: const BorderSide(color: Color(0xFF9C27B0), width: 2.0),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Story List
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: filteredStories.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(vertical: 40),
                                child: Column(
                                  children: [
                                    const Text("🎈", style: TextStyle(fontSize: 48)),
                                    const SizedBox(height: 12),
                                    Text(
                                      isHindi ? "कोई जादुई कहानी नहीं मिली!" : "No magic stories found!",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.purple.shade400,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      isHindi ? "कुछ और टाइप करके देखें!" : "Try typing something else!",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                                itemCount: filteredStories.length,
                                itemBuilder: (context, index) {
                                  final story = filteredStories[index];
                                  final isSelected = story.id == currentStory.id;
                                  final title = isHindi ? story.titleHindi : story.titleEnglish;
                                  
                                  final fullText = isHindi ? story.textHindi : story.textEnglish;
                                  final previewText = fullText.length > 55 
                                      ? "${fullText.substring(0, 52)}..." 
                                      : fullText;

                                  final globalIndex = storiesList.indexWhere((s) => s.id == story.id);
                                  final gradient = cardGradients[globalIndex % cardGradients.length];
                                  final themeColor = themeColors[globalIndex % themeColors.length];

                                  return TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0.0, end: 1.0),
                                    duration: Duration(milliseconds: 250 + index * 50),
                                    curve: Curves.easeOutBack,
                                    builder: (context, value, child) {
                                      return Transform.translate(
                                        offset: Offset(0, 30 * (1.0 - value)),
                                        child: Opacity(
                                          opacity: value.clamp(0.0, 1.0),
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.only(bottom: 12),
                                      child: AnimatedScale(
                                        scale: isSelected ? 1.025 : 1.0,
                                        duration: const Duration(milliseconds: 200),
                                        curve: Curves.easeOutBack,
                                        child: AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          decoration: BoxDecoration(
                                            gradient: isSelected 
                                                ? LinearGradient(colors: gradient)
                                                : null,
                                            color: isSelected ? null : themeColor.withValues(alpha: 0.04),
                                            borderRadius: BorderRadius.circular(24),
                                            border: Border.all(
                                              color: isSelected ? themeColor : themeColor.withValues(alpha: 0.20),
                                              width: isSelected ? 3.0 : 1.5,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: isSelected 
                                                    ? themeColor.withValues(alpha: 0.3)
                                                    : Colors.black.withValues(alpha: 0.02),
                                                blurRadius: isSelected ? 14 : 6,
                                                offset: isSelected ? const Offset(0, 6) : const Offset(0, 3),
                                              ),
                                            ],
                                          ),
                                          child: Material(
                                            color: Colors.transparent,
                                            child: InkWell(
                                              onTap: () {
                                                ref.read(selectedStoryProvider.notifier).state = story;
                                                Navigator.pop(context);
                                              },
                                              borderRadius: BorderRadius.circular(24),
                                              child: Container(
                                                padding: const EdgeInsets.all(14),
                                                child: Row(
                                                  children: [
                                                    // Emoji Badge in custom squircle circular badge
                                                    Container(
                                                      width: 46,
                                                      height: 46,
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        shape: BoxShape.circle,
                                                        border: Border.all(
                                                          color: isSelected ? themeColor : themeColor.withValues(alpha: 0.15),
                                                          width: 2.0,
                                                        ),
                                                        boxShadow: [
                                                          BoxShadow(
                                                            color: Colors.black.withValues(alpha: 0.05),
                                                            blurRadius: 4,
                                                            offset: const Offset(0, 2),
                                                          ),
                                                        ],
                                                      ),
                                                      alignment: Alignment.center,
                                                      child: Text(
                                                        story.emoji,
                                                        style: const TextStyle(fontSize: 24),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 14),
                                                    // Text details
                                                    Expanded(
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Row(
                                                            children: [
                                                              Text(
                                                                title,
                                                                style: TextStyle(
                                                                  fontSize: 16,
                                                                  fontWeight: FontWeight.w900,
                                                                  color: isSelected 
                                                                      ? themeColor 
                                                                      : const Color(0xFF37474F),
                                                                ),
                                                              ),
                                                              const SizedBox(width: 8),
                                                              // Dynamic badge tag for kid fun!
                                                              Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                                decoration: BoxDecoration(
                                                                  color: isSelected 
                                                                      ? Colors.white.withValues(alpha: 0.7) 
                                                                      : themeColor.withValues(alpha: 0.10),
                                                                  borderRadius: BorderRadius.circular(8),
                                                                ),
                                                                child: Text(
                                                                  getStoryTag(story.id, isHindi),
                                                                  style: TextStyle(
                                                                    fontSize: 9,
                                                                    fontWeight: FontWeight.w800,
                                                                    color: themeColor,
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          const SizedBox(height: 3),
                                                          Text(
                                                            previewText,
                                                            style: TextStyle(
                                                              fontSize: 12,
                                                              color: isSelected
                                                                  ? themeColor.withValues(alpha: 0.85)
                                                                  : Colors.grey.shade600,
                                                              fontWeight: FontWeight.w600,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    if (isSelected)
                                                      Container(
                                                        padding: const EdgeInsets.all(3),
                                                        decoration: const BoxDecoration(
                                                          color: Colors.white,
                                                          shape: BoxShape.circle,
                                                        ),
                                                        child: Icon(
                                                          Icons.check_circle_rounded,
                                                          color: themeColor,
                                                          size: 24,
                                                        ),
                                                      ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint("Building StoryBuddyScreen (Layout Container)");

    // 1. If the kid hasn't seen the intro, show the full screen splash screen
    final introSeen = ref.watch(introSeenProvider);
    if (!introSeen) {
      return const IntroSplash();
    }

    // 2. Initialize the background music player loop service
    ref.watch(musicServiceProvider);

    // 3. Watch language choice to toggle text content
    final selectedLanguage = ref.watch(languageProvider);
    final isHindi = selectedLanguage == AppLanguage.hindi;

    // 4. Watch the selected story
    final selectedStory = ref.watch(selectedStoryProvider);

    final storyText = isHindi ? selectedStory.textHindi : selectedStory.textEnglish;
    final storyTitle = isHindi ? selectedStory.titleHindi : selectedStory.titleEnglish;
    final storyEmoji = selectedStory.emoji;
    final quizQuestion = isHindi ? selectedStory.quizHindi : selectedStory.quizEnglish;

    // Reset quiz answers when switching languages
    ref.listen<AppLanguage>(languageProvider, (previous, next) {
      if (previous != next) {
        ref.read(quizProvider.notifier).reset();
        ref.read(ttsProvider.notifier).stop();
      }
    });

    // Reset quiz answers and stop TTS when switching stories
    ref.listen<Story>(selectedStoryProvider, (previous, next) {
      if (previous?.id != next.id) {
        ref.read(quizProvider.notifier).reset();
        ref.read(ttsProvider.notifier).stop();
      }
    });

    // Watch the TTS state to determine if we show the friendly error message
    final ttsState = ref.watch(ttsProvider);
    final isError = ttsState == TtsPlayState.error;

    return Scaffold(
      body: Container(
        // Soft kid-friendly pastel gradient background
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFE0F7FA), // Soft pastel mint/cyan
              Color(0xFFF3E5F5), // Soft pastel lavender/pink
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Title and subtitle grouped together on the left
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isHindi ? "कहानी दोस्त" : "Peblo Story Buddy",
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF006064), // Deep cyan header
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isHindi
                                ? "कहानी सुनें और पहेली का उत्तर दें!"
                                : "Listen to the story and answer the riddle!",
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF616161),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Stories Selection Button on the right
                    InkWell(
                      onTap: () => _showStorySelector(context, ref),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F7FA),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFF00ACC1),
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.book_rounded, color: Color(0xFF00838F), size: 18),
                            const SizedBox(width: 6),
                            Text(
                              isHindi ? "कहानियां" : "Stories",
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF006064),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // AI Buddy circular custom painted avatar
                const BuddyAvatar(),
                const SizedBox(height: 16),

                // Language and Voice Configuration panel
                const VoiceLanguageSelector(),
                const SizedBox(height: 18),

                // Error Message banner when speech fails
                AnimatedCrossFade(
                  firstChild: Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFCDD2), // soft pastel red
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFEF9A9A), width: 1.5),
                      ),
                      child: Row(
                        children: [
                          const Text(
                            "🤖",
                            style: TextStyle(fontSize: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isHindi ? "आवाज संपर्क खो गया!" : "Voice Connection Lost!",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFB71C1C),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isHindi
                                      ? "ओह, पिप की आवाज़ खो गई है! फिर से कोशिश करें?"
                                      : "Oops, Pip's voice got lost in the woods! Try again?",
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Color(0xFFC62828),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  secondChild: const SizedBox.shrink(),
                  crossFadeState: isError ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                  duration: const Duration(milliseconds: 300),
                ),

                // Story Card (Refreshed when story selection changes)
                StoryCard(
                  text: storyText,
                  title: storyTitle,
                  emoji: storyEmoji,
                ),
                const SizedBox(height: 18),

                // Play / Stop button widget
                ReadMeButton(storyText: storyText),
                const SizedBox(height: 16),

                // Speed Selector Widget
                const SpeedSelector(),
                const SizedBox(height: 20),

                // Quiz Card section (Fades & scales in springy style when audio completes)
                QuizCard(question: quizQuestion),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
