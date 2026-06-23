# AI Story Buddy

Welcome to the **AI Story Buddy** mobile application! This project was designed and built as a solution for the Peblo internship challenge, focusing on creating a rich, bilingual (English & Hindi) educational platform for young children.

The app features interactive stories narrated with synchronized Text-to-Speech (TTS) voice profiles, a dynamic animated buddy that reacts to story events, and interactive comprehension quizzes that challenge young minds.

---

## 1. Overview

The AI Story Buddy is an interactive bilingual edutainment application designed for Peblo's internship challenge. It engages young children with immersive story narration using on-device Text-to-Speech (TTS) alongside synchronized, dynamic facial expressions. Once a story narration completes, kids are presented with a data-driven riddle-based quiz to test their comprehension and problem-solving skills in a playful, rewarding environment.

---

## 2. Framework Choice

We chose [Flutter](https://flutter.dev) as the primary development framework for the following architectural and project-specific reasons:

- **Cross-Platform Native Delivery**: Enables compiling to both high-fidelity Android and iOS binaries from a single codebase, aligning with Peblo’s wide target audience.
- **Granular Performance Control**: The project brief highlights resource constraints on mid-range Android devices. Flutter provides precise widget-level rendering control. By leveraging `const` constructors and localized component state, we prevent costly layout/repaint cascades in sections of the tree that remain static.
- **Riverpod for Scoped State Management**: Instead of using global rebuild solutions or verbose frameworks, Riverpod allows us to isolate independent state contexts (audio playback, quiz state, UI options) into highly granular, compile-time safe providers. Rebuilding an animation or a quiz button does not force a rebuild of the static text layout or native audio drivers, which is critical for conserving CPU cycles.

---

## 3. Architecture

The project structure is organized under the [lib/](file:///d:/AI%20Story%20Buddy/lib) folder to enforce clean boundaries between layers:

- **[lib/models/](file:///d:/AI%20Story%20Buddy/lib/models)**: Defines the data contracts. [story.dart](file:///d:/AI%20Story%20Buddy/lib/models/story.dart) defines the [Story](file:///d:/AI%20Story%20Buddy/lib/models/story.dart#L4) schema, and [quiz_question.dart](file:///d:/AI%20Story%20Buddy/lib/models/quiz_question.dart) manages the [QuizQuestion](file:///d:/AI%20Story%20Buddy/lib/models/quiz_question.dart#L2) structure.
- **[lib/state/](file:///d:/AI%20Story%20Buddy/lib/state)**: Contains decoupled reactive state controllers. [tts_state.dart](file:///d:/AI%20Story%20Buddy/lib/state/tts_state.dart) manages voice narration lifecycle, [quiz_state.dart](file:///d:/AI%20Story%20Buddy/lib/state/quiz_state.dart) tracks answer submissions/mistakes, and [ui_state.dart](file:///d:/AI%20Story%20Buddy/lib/state/ui_state.dart) maintains general configuration (language, selected story, expression states).
- **[lib/widgets/](file:///d:/AI%20Story%20Buddy/lib/widgets)**: Houses reusable, performance-optimized UI elements such as [buddy_avatar.dart](file:///d:/AI%20Story%20Buddy/lib/widgets/buddy_avatar.dart), [quiz_card.dart](file:///d:/AI%20Story%20Buddy/lib/widgets/quiz_card.dart), [readme_button.dart](file:///d:/AI%20Story%20Buddy/lib/widgets/readme_button.dart), [story_card.dart](file:///d:/AI%20Story%20Buddy/lib/widgets/story_card.dart), [speed_selector.dart](file:///d:/AI%20Story%20Buddy/lib/widgets/speed_selector.dart), [voice_language_selector.dart](file:///d:/AI%20Story%20Buddy/lib/widgets/voice_language_selector.dart), and [music_mute_button.dart](file:///d:/AI%20Story%20Buddy/lib/widgets/music_mute_button.dart).
- **[lib/screens/](file:///d:/AI%20Story%20Buddy/lib/screens)**: Houses [story_buddy_screen.dart](file:///d:/AI%20Story%20Buddy/lib/screens/story_buddy_screen.dart), which coordinates the dashboard layout and displays notifications.
- **[lib/services/](file:///d:/AI%20Story%20Buddy/lib/services)**: Separates infrastructure wrappers. [music_service.dart](file:///d:/AI%20Story%20Buddy/lib/services/music_service.dart) manages the looping background music and [caching_service.dart](file:///d:/AI%20Story%20Buddy/lib/services/caching_service.dart) provides local audio caching mechanisms.

### Decoupled State Providers

We decoupled the core state machine into three distinct Riverpod providers:

1. **[ttsProvider](file:///d:/AI%20Story%20Buddy/lib/state/tts_state.dart#L268)**: Exposes a [TtsStateNotifier](file:///d:/AI%20Story%20Buddy/lib/state/tts_state.dart#L29) managing the current [TtsPlayState](file:///d:/AI%20Story%20Buddy/lib/state/tts_state.dart#L8) of speech.
2. **[quizProvider](file:///d:/AI%20Story%20Buddy/lib/state/quiz_state.dart#L76)**: Exposes a [QuizNotifier](file:///d:/AI%20Story%20Buddy/lib/state/quiz_state.dart#L45) tracking [QuizState](file:///d:/AI%20Story%20Buddy/lib/state/quiz_state.dart#L4) (selected options, correct answers, incorrect options, and shake indicators).
3. **[buddyExpressionProvider](file:///d:/AI%20Story%20Buddy/lib/state/ui_state.dart#L91)**: A read-only derived computed provider that determines the [BuddyExpression](file:///d:/AI%20Story%20Buddy/lib/state/ui_state.dart#L35) dynamically. If the quiz is solved correctly, the buddy becomes happy; if speech is active, the buddy talks; otherwise, it sits in an idle blinking state.

_Decoupling Rationale_: By keeping these scopes separated, continuous TTS progress updates do not trigger rebuilds of the static text or the quiz card. The quiz's incorrect attempt shakes do not interrupt TTS progress or background music streams.

---

## 4. Audio → Quiz Transition

The narration system is managed by [TtsStateNotifier](file:///d:/AI%20Story%20Buddy/lib/state/tts_state.dart#L29), which controls the [TtsPlayState](file:///d:/AI%20Story%20Buddy/lib/state/tts_state.dart#L8) transitions:

- `idle` $\rightarrow$ `loading` $\rightarrow$ `playing` $\rightarrow$ `paused` $\rightarrow$ `completed` (or `error`).

During initialization in the `_initTts` method:

- **`setStartHandler`** and **`setProgressHandler`** monitor speech status and trace active text offsets.
- **`setCompletionHandler`** triggers automatically when the speech engine finishes reading, shifting the state to `completed`.

Inside the [QuizCard](file:///d:/AI%20Story%20Buddy/lib/widgets/quiz_card.dart#L16) widget, we listen to [ttsProvider](file:///d:/AI%20Story%20Buddy/lib/state/tts_state.dart#L268). Once the state hits `TtsPlayState.completed`, `_entranceController` is triggered:

- **Entrance Animation**: Plays a springy, bouncing entrance using a `ScaleTransition` driven by `_scaleAnimation` (interpolating from scale `0.7` to `1.0` via `Curves.easeOutBack`) layered over a `FadeTransition` driven by `_fadeAnimation` (`Curves.easeIn`).

---

## 5. Data-Driven Quiz Renderer

The quiz structure is fully data-driven. The constructor [QuizQuestion.fromJson](file:///d:/AI%20Story%20Buddy/lib/models/quiz_question.dart#L15) parses JSON map representations containing the question, the options array, and the correct answer.

In the [QuizCard](file:///d:/AI%20Story%20Buddy/lib/widgets/quiz_card.dart#L16) layout, we map over options dynamically using a `ListView.builder`:

```dart
ListView.builder(
  shrinkWrap: true,
  physics: const NeverScrollableScrollPhysics(),
  itemCount: widget.question.options.length,
  itemBuilder: (context, index) {
    final option = widget.question.options[index];
    return QuizOptionButton(
      option: option,
      correctAnswer: widget.question.answer,
      onTap: () {
        quizNotifier.selectOption(option, widget.question.answer);
      },
    );
  },
)
```

This design is fully scalable. Whether the story's JSON defines 3, 4, or 5 options, the UI adjusts automatically without code modifications.

### JSON Flow Example

If the backend sends a new payload with 3 options instead of 4:

```json
{
  "question": "What did Sparky toast with his spark?",
  "options": ["A marshmallow", "An apple", "A slice of bread"],
  "answer": "A marshmallow"
}
```

1. [QuizQuestion.fromJson](file:///d:/AI%20Story%20Buddy/lib/models/quiz_question.dart#L15) parses the map, yielding a list with a length of `3`.
2. The `ListView.builder` renders exactly 3 isolated [QuizOptionButton](file:///d:/AI%20Story%20Buddy/lib/widgets/quiz_card.dart#L268) instances.
3. The options list matches the layout system instantly, and tap validation operates seamlessly against `"A marshmallow"`.

---

## 6. Caching Approach

Our narration architecture currently integrates [flutter_tts](https://pub.dev/packages/flutter_tts), which interfaces directly with local native speech synthesis engines (Google TTS on Android and AVFoundation on iOS). Because voice synthesis is performed locally on the fly, **on-device native TTS requires no remote caching**, which keeps the storage and network footprint minimal.

However, if migrating to premium cloud voice services (e.g. ElevenLabs), we implement a disk cache layer. The stub class [CachingService](file:///d:/AI%20Story%20Buddy/lib/services/caching_service.dart#L15) details this flow:

1. **Content-Hash Filename**: Generate a SHA-256 hash of the input story text:
   `final hash = sha256.convert(utf8.encode(storyText));`
   `final filename = '$hash.mp3';`
2. **Local Path Retrieval**: Use `path_provider` to access the application documents directory:
   `final dir = await getApplicationDocumentsDirectory();`
   `final file = File('${dir.path}/$filename');`
3. **Cache Lookup**: If `await file.exists()`, play it directly from local disk (zero network usage). Otherwise, fetch from the ElevenLabs REST API, stream the response to the user, and write the downloaded byte array into `file` for future playback.

---

## 7. Audio Loading & Failure Handling

Mobile apps often experience audio driver locks or network hiccups. We have built robust fallbacks to handle these scenarios:

1. **TTS Startup Watchdog (Timeout Fallback)**: In [TtsStateNotifier](file:///d:/AI%20Story%20Buddy/lib/state/tts_state.dart#L29), triggering speech starts a 10-second `Timer` in `_startTimeout()`. If native channels stall (common on old emulators/devices), the watchdog cancels the action and forces state into `TtsPlayState.error`.
2. **Loading State UI**: While loading, [ReadMeButton](file:///d:/AI%20Story%20Buddy/lib/widgets/readme_button.dart#L11) disables user input, dims its colors (pastel cyan), and replaces the icon with a circular loading indicator.
3. **Error State & Retry UI**: If speech throws an error or times out, the dashboard uses an `AnimatedCrossFade` to display a pastel red alert banner: _"Voice Connection Lost! Oops, Pip's voice got lost in the woods! Try again?"_. The action button transforms into a **Try Again** button with a refresh icon.
4. **Background Music Resiliency**: The background player ([MusicService](file:///d:/AI%20Story%20Buddy/lib/services/music_service.dart#L7)) streams loop audio from a remote URL. To prevent crashes or blank silent screens when internet access is spotty, initialization attempts execute in a retry loop using linear backoff (`3 seconds * retryCount`, maximum 4 attempts) before gracefully disabling the background music stream.

---

## 8. Performance Optimizations

1. **Scoped ConsumerWidgets**: Control elements like [ReadMeButton](file:///d:/AI%20Story%20Buddy/lib/widgets/readme_button.dart#L11) and [SpeedSelector](file:///d:/AI%20Story%20Buddy/lib/widgets/speed_selector.dart#L12) watch only their specific providers. This limits updates to minor leaf nodes, sparing expensive parent layouts from repainting during audio progress ticks.
2. **Const Constructors**: Heavy layout structures (like [StoryCard](file:///d:/AI%20Story%20Buddy/lib/widgets/story_card.dart#L10)) use `const` and watch no providers. Flutter marks these subtrees as static, skipping element regeneration entirely during state updates.
3. **CustomPainter Mascot**: Instead of loading heavy PNG frames or rendering heavy Lottie/rive vector assets, the mascot [BuddyAvatar](file:///d:/AI%20Story%20Buddy/lib/widgets/buddy_avatar.dart#L9) is hand-drawn using [BuddyPainter](file:///d:/AI%20Story%20Buddy/lib/widgets/buddy_avatar.dart#L96). Painting simple geometries (circles, beziers, lines) operates directly on the Canvas, bypassing asset decoding and memory pressure.
4. **Localized Animation Shakes**: In [QuizOptionButton](file:///d:/AI%20Story%20Buddy/lib/widgets/quiz_card.dart#L268), selecting a wrong answer initiates a shake transition (a decaying sine wave translation). By using an isolated `AnimationController` inside the button, the animation ticks update only that specific button widget rather than rebuilding the parent question card.
5. **Controller Disposal**: All state managers and animations implement strict disposal (e.g., `_entranceController.dispose()`, `_confettiController.dispose()`, `_timeoutTimer?.cancel()`), preventing memory leaks.
6. **Derived Providers**: [buddyExpressionProvider](file:///d:/AI%20Story%20Buddy/lib/state/ui_state.dart#L91) is a synchronous read-only computed provider. Rather than firing asynchronous updates, it maps state changes atomically, preventing garbage collection spikes.

---

## 9. Performance Profiling: Before/After

**Before:** ![before](screenshots/perf_before.png)
The quiz-reveal animation and confetti burst caused dropped frames (visible as red bars in the DevTools timeline), since the whole screen was rebuilding on every animation tick.

**After:** ![after](screenshots/perf_after.png)
Wrapping QuizCard in a RepaintBoundary and scoping the confetti Consumer to just that widget eliminated the rebuild cascade — frames stayed consistently under 16ms during the same interaction.

---

## 10. AI Usage & Judgment

I used AI assistance (Antigravity) to scaffold the Riverpod state notifiers, the data-driven quiz renderer, and the animation/haptics logic, then reviewed and refined the generated code. One thing that didn't work initially: setCompletionHandler on Android can fire inconsistently — especially on emulators, where the TTS engine sometimes never finishes initializing — so relying on it alone risked the quiz never appearing. I resolved it by adding a timeout-based fallback that forces the transition to the quiz state if no completion callback fires within a fixed window, so the app never silently hangs.

---

## 11. How to Run

### Setup Instructions

1. **Prerequisites**: Install the Flutter SDK (v3.19.0 or higher recommended) and configure your target simulator/emulator (Android SDK or Xcode).
2. **Get Dependencies**: Fetch the package lock configuration:
   ```bash
   flutter pub get
   ```
3. **Run Application**: Compile and run in debug mode:
   ```bash
   flutter run
   ```

### Platform Permissions & TTS Setup

- **Android**: Text-to-speech capabilities generally require no special manifest declarations. Ensure the device has a default TTS engine installed (e.g. Google Speech Services) in Settings > System > Language & Input.
- **iOS**: The native audio session is configured automatically, but if background narration is needed, enable Audio background modes in Xcode capabilities.
