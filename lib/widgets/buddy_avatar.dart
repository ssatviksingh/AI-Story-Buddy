import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/ui_state.dart';

/// A lightweight, vector-based widget that renders the AI Buddy ("Pip the Robot").
/// Uses [CustomPainter] and local animation ticking to animate talking, blinking,
/// and celebrating.
class BuddyAvatar extends ConsumerStatefulWidget {
  final BuddyExpression? overrideExpression;
  
  const BuddyAvatar({super.key, this.overrideExpression});

  @override
  ConsumerState<BuddyAvatar> createState() => _BuddyAvatarState();
}

class _BuddyAvatarState extends ConsumerState<BuddyAvatar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // A single controller ticking continuously to drive blinks and idle animation waves.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Scoped here to avoid rebuilding the entire screen when the expression changes.
    // Only the avatar repaints.
    final BuddyExpression expression = widget.overrideExpression ?? ref.watch(buddyExpressionProvider);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        double mouthOpenFactor = 0.0;
        double blinkFactor = 1.0;

        if (expression == BuddyExpression.talking) {
          // Create a rapid oscillatory mouth movement based on current milliseconds.
          final ms = DateTime.now().millisecondsSinceEpoch;
          mouthOpenFactor = (math.sin(ms * 0.015) + 1.0) / 2.0; // Oscillates between 0.0 and 1.0
        } else if (expression == BuddyExpression.idle) {
          // Blink cycle: triggers a blink near the end of the 4s animation loop.
          final value = _controller.value;
          if (value > 0.92 && value < 0.97) {
            final t = (value - 0.92) / 0.05; // Normalizes duration to 0.0 -> 1.0
            blinkFactor = (math.sin(t * math.pi - math.pi / 2) + 1.0) / 2.0;
          }
        }

        return Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.15),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withValues(alpha: 0.06),
                blurRadius: 16,
                spreadRadius: 4,
              ),
            ],
          ),
          alignment: Alignment.center,
          child: CustomPaint(
            size: const Size(120, 120),
            painter: BuddyPainter(
              expression: expression,
              mouthOpenFactor: mouthOpenFactor,
              blinkFactor: blinkFactor,
            ),
          ),
        );
      },
    );
  }
}

/// CustomPainter that draws the Pip character using basic geometries.
class BuddyPainter extends CustomPainter {
  final BuddyExpression expression;
  final double mouthOpenFactor;
  final double blinkFactor;

  BuddyPainter({
    required this.expression,
    required this.mouthOpenFactor,
    required this.blinkFactor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Paints definition
    final metallicPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFE082), Color(0xFFFFB74D)], // Soft honey gold/orange
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final screenPaint = Paint()
      ..color = const Color(0xFFFFFDE7) // Soft warm cream snout plate
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = const Color(0xFF5D4037) // Cozy cocoa brown outline
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    final cheekPaint = Paint()
      ..color = const Color(0xFFFF8A80).withValues(alpha: 0.75) // Rosy cheeks
      ..style = PaintingStyle.fill;

    final darkPaint = Paint()
      ..color = const Color(0xFF3E2723) // Soft dark brown eyes
      ..style = PaintingStyle.fill;

    final linePaint = Paint()
      ..color = const Color(0xFF3E2723) // Soft dark brown line strokes
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // 1. Draw Ears behind head (Cute round animal ears)
    final leftEarCenter = const Offset(32, 34);
    final rightEarCenter = const Offset(88, 34);
    final earInnerPaint = Paint()
      ..color = const Color(0xFFFFAB91) // Soft pink inner ear
      ..style = PaintingStyle.fill;

    // Outer ears
    canvas.drawCircle(leftEarCenter, 13, metallicPaint);
    canvas.drawCircle(rightEarCenter, 13, metallicPaint);
    canvas.drawCircle(leftEarCenter, 13, strokePaint);
    canvas.drawCircle(rightEarCenter, 13, strokePaint);

    // Inner ears
    canvas.drawCircle(leftEarCenter, 7, earInnerPaint);
    canvas.drawCircle(rightEarCenter, 7, earInnerPaint);

    // 2. Draw Sprout Stem & Leaf on Top (replacing robotic antenna)
    final stemPaint = Paint()
      ..color = const Color(0xFF8D6E63) // Branch brown
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    canvas.drawLine(Offset(center.dx, 35), Offset(center.dx, 20), stemPaint);

    final leafPaint = Paint()
      ..color = const Color(0xFF81C784) // Fresh green leaves
      ..style = PaintingStyle.fill;

    final leafStroke = Paint()
      ..color = const Color(0xFF2E7D32) // Deep green leaf veins
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    // Left leaf
    final leftLeafPath = Path()
      ..moveTo(center.dx, 20)
      ..cubicTo(center.dx - 10, 12, center.dx - 10, 24, center.dx, 20);
    canvas.drawPath(leftLeafPath, leafPaint);
    canvas.drawPath(leftLeafPath, leafStroke);

    // Right leaf
    final rightLeafPath = Path()
      ..moveTo(center.dx, 20)
      ..cubicTo(center.dx + 10, 12, center.dx + 10, 24, center.dx, 20);
    canvas.drawPath(rightLeafPath, leafPaint);
    canvas.drawPath(rightLeafPath, leafStroke);

    if (expression == BuddyExpression.happy) {
      // Small sparkle stars near the sprout
      final sparklePaint = Paint()
        ..color = const Color(0xFFFFD54F).withValues(alpha: 0.8)
        ..style = PaintingStyle.fill;
      _drawStar(canvas, Offset(center.dx - 15, 14), 5, sparklePaint);
      _drawStar(canvas, Offset(center.dx + 15, 14), 5, sparklePaint);
    }

    // 3. Draw Main Head Body (Soft round square)
    final headRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(20, 35, 80, 60),
      const Radius.circular(20),
    );
    canvas.drawRRect(headRect, metallicPaint);
    canvas.drawRRect(headRect, strokePaint);

    // 4. Draw Face Snout/Screen
    final screenRect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(26, 42, 68, 46),
      const Radius.circular(16),
    );
    canvas.drawRRect(screenRect, screenPaint);
    canvas.drawRRect(screenRect, strokePaint);

    // 5. Draw Cheeks
    canvas.drawCircle(const Offset(34, 73), 4, cheekPaint);
    canvas.drawCircle(const Offset(86, 73), 4, cheekPaint);

    // 6. Draw Eyes based on expression state
    final leftEyeCenter = const Offset(44, 60);
    final rightEyeCenter = const Offset(76, 60);

    if (expression == BuddyExpression.happy || expression == BuddyExpression.proud) {
      _drawArchEye(canvas, leftEyeCenter, linePaint);
      _drawArchEye(canvas, rightEyeCenter, linePaint);
    } else if (expression == BuddyExpression.wink) {
      // Left eye wink
      canvas.drawLine(Offset(leftEyeCenter.dx - 5, leftEyeCenter.dy), Offset(leftEyeCenter.dx + 5, leftEyeCenter.dy), linePaint);
      // Right eye open
      canvas.drawCircle(rightEyeCenter, 5.5, darkPaint);
      canvas.drawCircle(Offset(rightEyeCenter.dx - 2, rightEyeCenter.dy - 2), 1.8, Paint()..color = Colors.white);
    } else if (expression == BuddyExpression.surprised) {
      canvas.drawCircle(leftEyeCenter, 7.5, darkPaint);
      canvas.drawCircle(rightEyeCenter, 7.5, darkPaint);
      canvas.drawCircle(Offset(leftEyeCenter.dx - 2.2, leftEyeCenter.dy - 2.2), 2.2, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(rightEyeCenter.dx - 2.2, rightEyeCenter.dy - 2.2), 2.2, Paint()..color = Colors.white);
    } else if (expression == BuddyExpression.dizzy) {
      _drawCrossEye(canvas, leftEyeCenter, 6.0, linePaint);
      _drawCrossEye(canvas, rightEyeCenter, 6.0, linePaint);
    } else if (expression == BuddyExpression.sleepy) {
      _drawSleepyEye(canvas, leftEyeCenter, linePaint);
      _drawSleepyEye(canvas, rightEyeCenter, linePaint);
    } else if (expression == BuddyExpression.cool) {
      final sunglassesPaint = Paint()..color = const Color(0xFF263238)..style = PaintingStyle.fill;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: leftEyeCenter, width: 18, height: 12), const Radius.circular(3)), sunglassesPaint);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: rightEyeCenter, width: 18, height: 12), const Radius.circular(3)), sunglassesPaint);
      canvas.drawLine(leftEyeCenter, rightEyeCenter, Paint()..color = const Color(0xFF263238)..strokeWidth = 3.0);
    } else if (expression == BuddyExpression.giggle) {
      _drawSquintEye(canvas, leftEyeCenter, true, linePaint);
      _drawSquintEye(canvas, rightEyeCenter, false, linePaint);
    } else if (expression == BuddyExpression.love) {
      final heartPaint = Paint()..color = const Color(0xFFE53935)..style = PaintingStyle.fill;
      _drawHeart(canvas, leftEyeCenter, 13, heartPaint);
      _drawHeart(canvas, rightEyeCenter, 13, heartPaint);
    } else if (expression == BuddyExpression.starry) {
      final starPaint = Paint()..color = const Color(0xFFFFEB3B)..style = PaintingStyle.fill;
      _drawStar(canvas, leftEyeCenter, 13, starPaint);
      _drawStar(canvas, rightEyeCenter, 13, starPaint);
    } else if (expression == BuddyExpression.silly) {
      canvas.drawCircle(leftEyeCenter, 8.5, darkPaint);
      canvas.drawCircle(Offset(leftEyeCenter.dx - 2.5, leftEyeCenter.dy - 2.5), 2.5, Paint()..color = Colors.white);
      canvas.drawCircle(rightEyeCenter, 3.5, darkPaint);
      canvas.drawCircle(Offset(rightEyeCenter.dx - 1, rightEyeCenter.dy - 1), 1.0, Paint()..color = Colors.white);
    } else if (expression == BuddyExpression.excited) {
      canvas.drawCircle(leftEyeCenter, 7.5, darkPaint);
      canvas.drawCircle(rightEyeCenter, 7.5, darkPaint);
      final miniStarPaint = Paint()..color = Colors.white..style = PaintingStyle.fill;
      _drawStar(canvas, Offset(leftEyeCenter.dx - 1.5, leftEyeCenter.dy - 1.5), 4.5, miniStarPaint);
      _drawStar(canvas, Offset(rightEyeCenter.dx - 1.5, rightEyeCenter.dy - 1.5), 4.5, miniStarPaint);
    } else {
      // Standard circular eyes (idle, talking, tongue)
      final eyeRadius = 5.5;
      final verticalScale = blinkFactor;

      // Draw left eye
      canvas.save();
      canvas.translate(leftEyeCenter.dx, leftEyeCenter.dy);
      canvas.scale(1.0, verticalScale);
      canvas.drawCircle(Offset.zero, eyeRadius, darkPaint);
      if (blinkFactor > 0.5) {
        canvas.drawCircle(const Offset(-2, -2), 1.8, Paint()..color = Colors.white);
      }
      canvas.restore();

      // Draw right eye
      canvas.save();
      canvas.translate(rightEyeCenter.dx, rightEyeCenter.dy);
      canvas.scale(1.0, verticalScale);
      canvas.drawCircle(Offset.zero, eyeRadius, darkPaint);
      if (blinkFactor > 0.5) {
        canvas.drawCircle(const Offset(-2, -2), 1.8, Paint()..color = Colors.white);
      }
      canvas.restore();
    }

    // 7. Draw Mouth based on expression state
    final mouthCenter = const Offset(60, 74);

    if (expression == BuddyExpression.happy || 
        expression == BuddyExpression.excited || 
        expression == BuddyExpression.starry || 
        expression == BuddyExpression.love) {
      final smileRect = Rect.fromLTWH(mouthCenter.dx - 8, mouthCenter.dy - 2, 16, 12);
      final smilePath = Path()
        ..moveTo(mouthCenter.dx - 8, mouthCenter.dy)
        ..arcTo(smileRect, 0, math.pi, true)
        ..close();
      canvas.drawPath(smilePath, Paint()..color = const Color(0xFFD32F2F));
      canvas.drawPath(smilePath, linePaint);
    } else if (expression == BuddyExpression.wink || 
               expression == BuddyExpression.giggle || 
               expression == BuddyExpression.proud) {
      final crookedSmilePath = Path()
        ..moveTo(mouthCenter.dx - 7, mouthCenter.dy)
        ..quadraticBezierTo(mouthCenter.dx + 1, mouthCenter.dy + 5, mouthCenter.dx + 7, mouthCenter.dy - 2);
      canvas.drawPath(crookedSmilePath, linePaint);
    } else if (expression == BuddyExpression.tongue) {
      final tongueMouthPaint = Paint()..color = const Color(0xFF004D40)..style = PaintingStyle.fill;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: mouthCenter, width: 10, height: 7), const Radius.circular(2)), tongueMouthPaint);
      
      final tonguePaint = Paint()..color = const Color(0xFFFF5252)..style = PaintingStyle.fill;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(mouthCenter.dx - 4, mouthCenter.dy + 1, 8, 8), const Radius.circular(3)), tonguePaint);
      
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: mouthCenter, width: 10, height: 7), const Radius.circular(2)), linePaint);
    } else if (expression == BuddyExpression.surprised || expression == BuddyExpression.sleepy) {
      final yawnRadius = expression == BuddyExpression.surprised ? 7.0 : 4.5;
      canvas.drawCircle(mouthCenter, yawnRadius, darkPaint);
    } else if (expression == BuddyExpression.dizzy || expression == BuddyExpression.silly) {
      final wavyPath = Path()
        ..moveTo(mouthCenter.dx - 8, mouthCenter.dy)
        ..quadraticBezierTo(mouthCenter.dx - 4, mouthCenter.dy - 3, mouthCenter.dx, mouthCenter.dy)
        ..quadraticBezierTo(mouthCenter.dx + 4, mouthCenter.dy + 3, mouthCenter.dx + 8, mouthCenter.dy);
      canvas.drawPath(wavyPath, linePaint);
    } else if (expression == BuddyExpression.cool) {
      canvas.drawLine(Offset(mouthCenter.dx - 6, mouthCenter.dy + 2), Offset(mouthCenter.dx + 6, mouthCenter.dy - 2), linePaint);
    } else if (expression == BuddyExpression.talking) {
      final mouthHeight = 3.0 + (10.0 * mouthOpenFactor);
      final mouthWidth = 8.0;
      final mouthRect = Rect.fromCenter(
        center: mouthCenter,
        width: mouthWidth,
        height: mouthHeight,
      );
      canvas.drawOval(mouthRect, darkPaint);
    } else {
      final idleSmilePath = Path()
        ..moveTo(mouthCenter.dx - 6, mouthCenter.dy)
        ..quadraticBezierTo(mouthCenter.dx, mouthCenter.dy + 4, mouthCenter.dx + 6, mouthCenter.dy);
      canvas.drawPath(idleSmilePath, linePaint);
    }

    // 8. Sleepy extra zZ animation bubble
    if (expression == BuddyExpression.sleepy) {
      final zPaint = Paint()
        ..color = const Color(0xFF6A1B9A).withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      
      final zPath = Path()
        ..moveTo(92, 22)
        ..lineTo(98, 22)
        ..lineTo(92, 28)
        ..lineTo(98, 28);
      canvas.drawPath(zPath, zPaint);

      final zPath2 = Path()
        ..moveTo(100, 10)
        ..lineTo(108, 10)
        ..lineTo(100, 18)
        ..lineTo(108, 18);
      canvas.drawPath(zPath2, Paint()
        ..color = const Color(0xFF6A1B9A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0);
    }
  }

  void _drawArchEye(Canvas canvas, Offset center, Paint paint) {
    final path = Path()
      ..moveTo(center.dx - 6, center.dy + 2)
      ..quadraticBezierTo(center.dx, center.dy - 6, center.dx + 6, center.dy + 2);
    canvas.drawPath(path, paint);
  }

  void _drawCrossEye(Canvas canvas, Offset center, double size, Paint paint) {
    canvas.drawLine(Offset(center.dx - size/2, center.dy - size/2), Offset(center.dx + size/2, center.dy + size/2), paint);
    canvas.drawLine(Offset(center.dx + size/2, center.dy - size/2), Offset(center.dx - size/2, center.dy + size/2), paint);
  }

  void _drawSleepyEye(Canvas canvas, Offset center, Paint paint) {
    final path = Path()
      ..moveTo(center.dx - 6, center.dy - 2)
      ..quadraticBezierTo(center.dx, center.dy + 4, center.dx + 6, center.dy - 2);
    canvas.drawPath(path, paint);
  }

  void _drawSquintEye(Canvas canvas, Offset center, bool isLeft, Paint paint) {
    final path = Path();
    if (isLeft) {
      path.moveTo(center.dx + 5, center.dy - 4);
      path.lineTo(center.dx - 5, center.dy);
      path.lineTo(center.dx + 5, center.dy + 4);
    } else {
      path.moveTo(center.dx - 5, center.dy - 4);
      path.lineTo(center.dx + 5, center.dy);
      path.lineTo(center.dx - 5, center.dy + 4);
    }
    canvas.drawPath(path, paint);
  }

  void _drawHeart(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    final width = size;
    final height = size;
    path.moveTo(center.dx, center.dy - height / 4);
    path.cubicTo(center.dx - width / 2, center.dy - height / 2, center.dx - width, center.dy + height / 6, center.dx, center.dy + height / 2);
    path.cubicTo(center.dx + width, center.dy + height / 6, center.dx + width / 2, center.dy - height / 2, center.dx, center.dy - height / 4);
    path.close();
    canvas.drawPath(path, paint);
  }

  void _drawStar(Canvas canvas, Offset center, double size, Paint paint) {
    final path = Path();
    final half = size / 2;
    path.moveTo(center.dx, center.dy - half);
    path.quadraticBezierTo(center.dx, center.dy, center.dx + half, center.dy);
    path.quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + half);
    path.quadraticBezierTo(center.dx, center.dy, center.dx - half, center.dy);
    path.quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - half);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant BuddyPainter oldDelegate) {
    return oldDelegate.expression != expression ||
        oldDelegate.mouthOpenFactor != mouthOpenFactor ||
        oldDelegate.blinkFactor != blinkFactor;
  }
}
