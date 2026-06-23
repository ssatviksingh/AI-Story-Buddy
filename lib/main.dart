import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/story_buddy_screen.dart';

void main() {
  runApp(
    // Wrap the app in a ProviderScope to enable Riverpod state management.
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Story Buddy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        // Playful, vibrant color scheme tailored for kids' edutainment
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00ACC1), // friendly deep cyan
          primary: const Color(0xFF00ACC1),
          secondary: const Color(0xFF6A1B9A), // friendly deep purple
        ),
        // Clean, rounded, highly legible design
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      home: const StoryBuddyScreen(),
    );
  }
}
