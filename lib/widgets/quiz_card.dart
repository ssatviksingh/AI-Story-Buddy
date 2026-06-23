import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import '../models/quiz_question.dart';
import '../state/quiz_state.dart';
import '../state/tts_state.dart';

/// The interactive quiz container.
///
/// **Performance Optimization Note:**
/// - Uses a local [AnimationController] for springy entrance.
/// - Uses [ref.listen] to trigger confetti and shake animations cleanly,
///   preventing infinite loops or wasteful repaints.
class QuizCard extends ConsumerStatefulWidget {
  final QuizQuestion question;

  const QuizCard({
    super.key,
    required this.question,
  });

  @override
  ConsumerState<QuizCard> createState() => _QuizCardState();
}

class _QuizCardState extends ConsumerState<QuizCard> with SingleTickerProviderStateMixin {
  late AnimationController _entranceController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late ConfettiController _confettiController;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    // Configure springy bounce entrance (Curves.easeOutBack)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeOutBack,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: Curves.easeIn,
      ),
    );

    // Initialize confetti blast configuration
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Scoped here to avoid rebuilding the story card on quiz state changes
    debugPrint("Building QuizCard container");

    final ttsState = ref.watch(ttsProvider);
    final quizState = ref.watch(quizProvider);
    final quizNotifier = ref.read(quizProvider.notifier);

    // Check TTS completion to trigger entrance animation
    if (ttsState == TtsPlayState.completed) {
      if (!_isVisible) {
        _isVisible = true;
        _entranceController.forward();
      }
    } else {
      if (_isVisible) {
        _isVisible = false;
        _entranceController.reverse();
      }
    }

    // Listen to quiz state to trigger celebration confetti
    ref.listen<QuizState>(quizProvider, (previous, next) {
      if (next.isCorrect == true && previous?.isCorrect != true) {
        _confettiController.play();
      } else if (next.isCorrect == null) {
        _confettiController.stop();
      }
    });

    return AnimatedBuilder(
      animation: _entranceController,
      builder: (context, child) {
        if (_entranceController.value == 0.0) {
          return const SizedBox.shrink();
        }

        return FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: child,
          ),
        );
      },
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFFE1BEE7), // Soft purple border
                width: 2.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withValues(alpha: 0.04),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Quiz Badge Header
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3E5F5), // Light purple
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      "🧩 QUIZ TIME!",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF6A1B9A), // Deep purple text
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.question.question,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF37474F), // Slate dark
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // Data-driven list rendering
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
                ),

                // Success celebration panel
                if (quizState.isCorrect == true) ...[
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFA5D6A7), width: 1.5),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "🎉 Awesome Job! 🎉",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          "You helped Pip find his shiny gear!",
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF388E3C),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: () {
                            quizNotifier.reset();
                            // Stop TTS state to reset the flow back to initial state
                            ref.read(ttsProvider.notifier).stop();
                          },
                          icon: const Icon(Icons.refresh_rounded, color: Color(0xFF2E7D32)),
                          label: const Text(
                            "Try Again",
                            style: TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Confetti widget overlay
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [
              Colors.red,
              Colors.blue,
              Colors.green,
              Colors.yellow,
              Colors.pink,
              Colors.orange,
              Colors.purple,
            ],
          ),
        ],
      ),
    );
  }
}

/// A dedicated button for each quiz choice, containing its own shake animation.
///
/// **Performance Optimization Note:**
/// - Localizes [AnimationController] and [Transform] to the specific option being selected.
/// - Selecting a wrong answer shakes ONLY that option button, avoiding repaint
///   on the other options or the question text container.
class QuizOptionButton extends ConsumerStatefulWidget {
  final String option;
  final String correctAnswer;
  final VoidCallback onTap;

  const QuizOptionButton({
    super.key,
    required this.option,
    required this.correctAnswer,
    required this.onTap,
  });

  @override
  ConsumerState<QuizOptionButton> createState() => _QuizOptionButtonState();
}

class _QuizOptionButtonState extends ConsumerState<QuizOptionButton> with SingleTickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  int _lastShakeNonce = 0;

  @override
  void initState() {
    super.initState();
    // 400ms shake duration
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _shakeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  void _triggerShake() {
    HapticFeedback.mediumImpact();
    _shakeController.forward(from: 0.0);
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizProvider);

    // If this option was selected and was incorrect, trigger the shake animation
    if (quizState.selectedOption == widget.option &&
        quizState.isCorrect == false &&
        quizState.shakeTriggerNonce != _lastShakeNonce) {
      _lastShakeNonce = quizState.shakeTriggerNonce;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _triggerShake();
      });
    }

    final isSelected = quizState.selectedOption == widget.option;
    final isCorrectOption = widget.option == widget.correctAnswer;
    final isIncorrectAttempt = quizState.incorrectAttempts.contains(widget.option);

    Color cardBgColor = Colors.white;
    Color borderColor = const Color(0xFFECEFF1);
    Color textColor = const Color(0xFF455A64);

    if (quizState.isCorrect == true && isCorrectOption) {
      // Correct celebration styling
      cardBgColor = const Color(0xFFE8F5E9);
      borderColor = const Color(0xFF81C784);
      textColor = const Color(0xFF2E7D32);
    } else if (isIncorrectAttempt) {
      // Wrong choice styling
      cardBgColor = const Color(0xFFFFEBEE);
      borderColor = const Color(0xFFEF5350);
      textColor = const Color(0xFFC62828);
    } else if (isSelected) {
      // Temporarily selected styling
      cardBgColor = const Color(0xFFE0F7FA);
      borderColor = const Color(0xFF4DD0E1);
      textColor = const Color(0xFF006064);
    }

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        double dx = 0.0;
        if (_shakeController.isAnimating) {
          final t = _shakeAnimation.value;
          // Decaying sine wave math: sin(t * cycles * pi) * maxAmplitude * decay
          final radians = t * 4 * math.pi;
          final amplitude = (1.0 - t) * 14.0;
          dx = math.sin(radians) * amplitude;
        }

        return Transform.translate(
          offset: Offset(dx, 0.0),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: cardBgColor,
              borderRadius: BorderRadius.circular(16),
              elevation: isSelected ? 1 : 0,
              child: InkWell(
                onTap: quizState.isCorrect == true ? null : widget.onTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: borderColor,
                      width: 2.0,
                    ),
                  ),
                  child: Text(
                    widget.option,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: textColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
