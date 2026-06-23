import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Immutable class representing the state of the quiz.
class QuizState {
  /// The option currently selected by the user.
  final String? selectedOption;

  /// Whether the selected option is correct.
  /// - `null`: Unanswered.
  /// - `true`: Correct answer.
  /// - `false`: Incorrect answer.
  final bool? isCorrect;

  /// A set of all incorrect options chosen in this session.
  /// Helps style wrong options and track retries.
  final Set<String> incorrectAttempts;

  /// Nonce incremented on each incorrect choice.
  /// Allows the UI to trigger a fresh shake animation even if the user taps the same wrong answer.
  final int shakeTriggerNonce;

  const QuizState({
    this.selectedOption,
    this.isCorrect,
    this.incorrectAttempts = const {},
    this.shakeTriggerNonce = 0,
  });

  QuizState copyWith({
    String? selectedOption,
    bool? isCorrect,
    Set<String>? incorrectAttempts,
    int? shakeTriggerNonce,
  }) {
    return QuizState(
      selectedOption: selectedOption ?? this.selectedOption,
      isCorrect: isCorrect ?? this.isCorrect,
      incorrectAttempts: incorrectAttempts ?? this.incorrectAttempts,
      shakeTriggerNonce: shakeTriggerNonce ?? this.shakeTriggerNonce,
    );
  }
}

/// StateNotifier responsible for validating quiz submissions.
class QuizNotifier extends StateNotifier<QuizState> {
  QuizNotifier() : super(const QuizState());

  /// Logic invoked when the user selects a quiz option.
  /// Validates the selection against the [correctAnswer].
  void selectOption(String option, String correctAnswer) {
    // If they already got it correct, lock input.
    if (state.isCorrect == true) return;

    if (option == correctAnswer) {
      state = state.copyWith(
        selectedOption: option,
        isCorrect: true,
      );
    } else {
      state = state.copyWith(
        selectedOption: option,
        isCorrect: false,
        incorrectAttempts: {...state.incorrectAttempts, option},
        shakeTriggerNonce: state.shakeTriggerNonce + 1,
      );
    }
  }

  /// Resets the quiz back to the initial, unanswered state.
  void reset() {
    state = const QuizState();
  }
}

/// Provider exposing the [QuizNotifier] and its [QuizState].
final quizProvider = StateNotifierProvider<QuizNotifier, QuizState>((ref) {
  return QuizNotifier();
});
