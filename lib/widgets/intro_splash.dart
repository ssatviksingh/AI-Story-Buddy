import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/ui_state.dart';
import 'buddy_avatar.dart';

/// An opening splash intro screen that presents a fun, interactive animation for kids.
class IntroSplash extends ConsumerStatefulWidget {
  const IntroSplash({super.key});

  @override
  ConsumerState<IntroSplash> createState() => _IntroSplashState();
}

class _IntroSplashState extends ConsumerState<IntroSplash> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _bounceAnimation;
  late Animation<double> _rotationAnimation;

  final List<_StarParticle> _particles = List.generate(20, (index) => _StarParticle());

  final AudioPlayer _sfxPlayer = AudioPlayer();

  final List<Map<String, dynamic>> _expressions = [
    {
      'expression': BuddyExpression.happy,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-cartoon-voice-laugh-343.mp3',
    },
    {
      'expression': BuddyExpression.wink,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-winning-chime-2038.mp3',
    },
    {
      'expression': BuddyExpression.tongue,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-cartoon-monkey-laugh-100.mp3',
    },
    {
      'expression': BuddyExpression.surprised,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-funny-gasp-2856.mp3',
    },
    {
      'expression': BuddyExpression.dizzy,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-cartoon-fail-ufo-accent-2917.mp3',
    },
    {
      'expression': BuddyExpression.sleepy,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-funny-fail-low-tone-2876.mp3',
    },
    {
      'expression': BuddyExpression.cool,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-retro-arcade-casino-notification-211.mp3',
    },
    {
      'expression': BuddyExpression.giggle,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-cartoon-toy-whistle-2924.mp3',
    },
    {
      'expression': BuddyExpression.love,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-magic-sparkle-chime-2033.mp3',
    },
    {
      'expression': BuddyExpression.starry,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-arcade-game-jump-coin-216.mp3',
    },
    {
      'expression': BuddyExpression.silly,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-cartoon-kitty-meow-119.mp3',
    },
    {
      'expression': BuddyExpression.excited,
      'sound': 'https://assets.mixkit.co/sfx/preview/mixkit-funny-retro-game-over-1941.mp3',
    },
  ];

  BuddyExpression _currentPipExpression = BuddyExpression.idle;
  double _pipScale = 1.0;
  double _pipRotation = 0.0;
  bool _isPipHappy = false;

  @override
  void initState() {
    super.initState();
    // Drifts and pulses particles and backgrounds
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeInOutBack),
      ),
    );

    _bounceAnimation = Tween<double>(begin: 0.0, end: -25.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.2, 0.8, curve: Curves.easeInOutSine),
      ),
    );

    _rotationAnimation = Tween<double>(begin: -0.08, end: 0.08).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.1, 0.9, curve: Curves.easeInOutSine),
      ),
    );
  }

  void _onPipTapped() {
    if (_isPipHappy) return;

    final randomIdx = math.Random().nextInt(_expressions.length);
    final chosen = _expressions[randomIdx];
    final expression = chosen['expression'] as BuddyExpression;
    final soundUrl = chosen['sound'] as String;

    final isMuted = ref.read(musicMutedProvider);
    if (!isMuted) {
      try {
        _sfxPlayer.play(UrlSource(soundUrl));
      } catch (e) {
        debugPrint("Error playing interactive sfx: $e");
      }
    }

    HapticFeedback.vibrate();
    setState(() {
      _isPipHappy = true;
      _currentPipExpression = expression;
      _pipScale = 1.35;
      _pipRotation = 2 * math.pi;
    });

    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        setState(() {
          _isPipHappy = false;
          _currentPipExpression = BuddyExpression.idle;
          _pipScale = 1.0;
          _pipRotation = 0.0;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _sfxPlayer.stop();
    _sfxPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTapDown: (details) {
          final box = context.findRenderObject() as RenderBox?;
          if (box == null) return;
          final size = box.size;
          final pos = details.localPosition;
          
          bool poppedAny = false;
          
          for (var p in _particles) {
            if (p.popped) continue;
            // Calculate current Y position (replicate Painter math)
            double y = (p.yStart - (_controller.value * p.speed)) * size.height;
            if (y < -30) {
              y += size.height + 60;
            } else if (y > size.height + 30) {
              y -= size.height + 60;
            }
            
            double x = p.x * size.width;
            
            final dist = (pos - Offset(x, y)).distance;
            if (dist < p.size + 15) { // generous popping zone
              p.pop();
              poppedAny = true;
            }
          }
          
          if (poppedAny) {
            HapticFeedback.mediumImpact();
            setState(() {});
          }
        },
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFE1F5FE), // Soft sky blue
                Color(0xFFE8EAF6), // Soft indigo
                Color(0xFFF3E5F5), // Soft lavender
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // 1. Floating Background Particles, Sun, Clouds, and Hills
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _ParticlePainter(particles: _particles, t: _controller.value),
                    );
                  },
                ),
              ),

              // 2. Main Content
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Heading Text
                      Column(
                        children: const [
                          Text(
                            "✨ PEBLO ✨",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF6A1B9A),
                              letterSpacing: 3,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            "Magical Story Buddy",
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF006064),
                              shadows: [
                                Shadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 4),
                                )
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),

                      // Bouncing & Spinning Pip Avatar inside a glowing pulsing halo
                      Center(
                        child: GestureDetector(
                          onTap: _onPipTapped,
                          child: AnimatedBuilder(
                            animation: _controller,
                            builder: (context, child) {
                              // Pulsing glow radius
                              final pulseValue = (math.sin(_controller.value * 2 * math.pi) + 1.0) / 2.0;
                              final glowRadius = 16.0 + pulseValue * 14.0;

                              return Transform.translate(
                                offset: Offset(0.0, _bounceAnimation.value),
                                child: Transform.rotate(
                                  angle: _rotationAnimation.value + _pipRotation,
                                  child: Transform.scale(
                                    scale: _scaleAnimation.value * _pipScale,
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white.withValues(alpha: 0.75),
                                        border: Border.all(
                                          color: const Color(0xFF00ACC1),
                                          width: 4,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFEA80FC).withValues(alpha: 0.35),
                                            blurRadius: glowRadius,
                                            spreadRadius: glowRadius * 0.25,
                                          ),
                                          BoxShadow(
                                            color: const Color(0xFF80DEEA).withValues(alpha: 0.45),
                                            blurRadius: glowRadius * 0.7,
                                            spreadRadius: glowRadius * 0.1,
                                          ),
                                        ],
                                      ),
                                      child: BuddyAvatar(
                                        overrideExpression: _currentPipExpression != BuddyExpression.idle ? _currentPipExpression : null,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),

                      // Call to Action Area
                      Column(
                        children: [
                          const Text(
                            "Hello Friend! 🤖 I'm Pip!\nLet's read magical stories and solve fun riddles together!",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF37474F),
                              height: 1.4,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "👉 Tap on Pip or pop bubbles for fun! 🎈",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6A1B9A),
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Large Pulse / Start Button
                          _PulseButton(
                            onTap: () {
                              ref.read(introSeenProvider.notifier).state = true;
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulseButton extends StatefulWidget {
  final VoidCallback onTap;

  const _PulseButton({required this.onTap});

  @override
  State<_PulseButton> createState() => _PulseButtonState();
}

class _PulseButtonState extends State<_PulseButton> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseScale;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _pulseScale = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _pulseScale,
      child: ElevatedButton(
        onPressed: widget.onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFEF5350), // Coral red/pink
          foregroundColor: Colors.white,
          elevation: 10,
          shadowColor: const Color(0xFFEF5350).withValues(alpha: 0.5),
          padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Let's Play! 🚀",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum ParticleType { bubble, star }

class _StarParticle {
  double x = math.Random().nextDouble();
  double yStart = math.Random().nextDouble();
  double size = 12.0 + math.Random().nextDouble() * 16.0;
  double speed = 0.02 + math.Random().nextDouble() * 0.05;
  ParticleType type = math.Random().nextBool() ? ParticleType.bubble : ParticleType.star;
  Color color = [
    const Color(0xFF80DEEA), // cyan
    const Color(0xFFFF8A80), // coral
    const Color(0xFFFFD54F), // yellow
    const Color(0xFFEA80FC), // purple
    const Color(0xFFA5D6A7), // green
  ][math.Random().nextInt(5)];

  bool popped = false;
  double popProgress = 0.0;

  void pop() {
    popped = true;
    popProgress = 0.0;
  }

  void reset() {
    x = math.Random().nextDouble();
    yStart = 1.1; // start from bottom
    size = 12.0 + math.Random().nextDouble() * 16.0;
    speed = 0.02 + math.Random().nextDouble() * 0.05;
    type = math.Random().nextBool() ? ParticleType.bubble : ParticleType.star;
    color = [
      const Color(0xFF80DEEA),
      const Color(0xFFFF8A80),
      const Color(0xFFFFD54F),
      const Color(0xFFEA80FC),
      const Color(0xFFA5D6A7),
    ][math.Random().nextInt(5)];
    popped = false;
    popProgress = 0.0;
  }
}

class _ParticlePainter extends CustomPainter {
  final List<_StarParticle> particles;
  final double t; // ranges 0.0 -> 1.0 back and forth

  _ParticlePainter({required this.particles, required this.t});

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

  void _drawCloud(Canvas canvas, Offset position, double scale, double opacity) {
    final cloudPaint = Paint()
      ..color = Colors.white.withValues(alpha: opacity)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(position.dx - 15 * scale, position.dy + 2 * scale), 12 * scale, cloudPaint);
    canvas.drawCircle(Offset(position.dx + 15 * scale, position.dy + 2 * scale), 10 * scale, cloudPaint);
    canvas.drawCircle(Offset(position.dx, position.dy - 6 * scale), 16 * scale, cloudPaint);
    
    final baseRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(position.dx, position.dy + 6 * scale), width: 44 * scale, height: 12 * scale),
      Radius.circular(6 * scale),
    );
    canvas.drawRRect(baseRect, cloudPaint);
  }

  void _drawFlowers(Canvas canvas, Size size) {
    final stemPaint = Paint()
      ..color = const Color(0xFF81C784)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    
    final petalPaint = Paint()..style = PaintingStyle.fill;
    
    final flowerPositions = [
      Offset(size.width * 0.15, size.height - 25),
      Offset(size.width * 0.35, size.height - 38),
      Offset(size.width * 0.72, size.height - 28),
      Offset(size.width * 0.88, size.height - 20),
    ];

    final flowerColors = [
      const Color(0xFFFF8A80), // Coral
      const Color(0xFFEA80FC), // Purple
      const Color(0xFFFFD54F), // Yellow
      const Color(0xFFFF8A80),
    ];

    for (int i = 0; i < flowerPositions.length; i++) {
      final pos = flowerPositions[i];
      final col = flowerColors[i];

      // Stem
      canvas.drawLine(pos, Offset(pos.dx, pos.dy - 12), stemPaint);
      
      // Leaves
      canvas.drawLine(Offset(pos.dx, pos.dy - 6), Offset(pos.dx - 4, pos.dy - 8), stemPaint);
      canvas.drawLine(Offset(pos.dx, pos.dy - 4), Offset(pos.dx + 4, pos.dy - 6), stemPaint);

      // Petals
      final center = Offset(pos.dx, pos.dy - 12);
      petalPaint.color = col;
      canvas.drawCircle(Offset(center.dx - 3, center.dy), 3, petalPaint);
      canvas.drawCircle(Offset(center.dx + 3, center.dy), 3, petalPaint);
      canvas.drawCircle(Offset(center.dx, center.dy - 3), 3, petalPaint);
      canvas.drawCircle(Offset(center.dx, center.dy + 3), 3, petalPaint);

      // Center yellow core
      petalPaint.color = const Color(0xFFFFD54F);
      canvas.drawCircle(center, 2, petalPaint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Smiling Sun in the top-right corner
    final sunCenter = Offset(size.width * 0.86, size.height * 0.12);
    final sunRadius = 24.0;

    // Rays
    final raysPaint = Paint()
      ..color = const Color(0xFFFFD54F).withValues(alpha: 0.6)
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;
    
    canvas.save();
    canvas.translate(sunCenter.dx, sunCenter.dy);
    canvas.rotate(t * 2 * math.pi * 0.06);
    for (int i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      canvas.drawLine(
        Offset(math.cos(angle) * (sunRadius + 6), math.sin(angle) * (sunRadius + 6)),
        Offset(math.cos(angle) * (sunRadius + 14), math.sin(angle) * (sunRadius + 14)),
        raysPaint,
      );
    }
    canvas.restore();

    final sunPaint = Paint()
      ..color = const Color(0xFFFFB74D)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(sunCenter, sunRadius, sunPaint);
    
    final sunInnerPaint = Paint()
      ..color = const Color(0xFFFFD54F)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(sunCenter, sunRadius - 3.5, sunInnerPaint);

    final facePaint = Paint()
      ..color = const Color(0xFFE65100)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(Offset(sunCenter.dx - 5, sunCenter.dy - 3), 1.5, Paint()..color = const Color(0xFFE65100));
    canvas.drawCircle(Offset(sunCenter.dx + 5, sunCenter.dy - 3), 1.5, Paint()..color = const Color(0xFFE65100));
    
    final smilePath = Path()
      ..moveTo(sunCenter.dx - 5, sunCenter.dy + 3)
      ..quadraticBezierTo(sunCenter.dx, sunCenter.dy + 8, sunCenter.dx + 5, sunCenter.dy + 3);
    canvas.drawPath(smilePath, facePaint);

    // 2. Draw drifting fluffy clouds
    double cloud1X = ((t * 0.08 + 0.15) % 1.3 - 0.15) * size.width;
    _drawCloud(canvas, Offset(cloud1X, size.height * 0.22), 1.1, 0.65);

    double cloud2X = (1.2 - (t * 0.05 + 0.2) % 1.3) * size.width;
    _drawCloud(canvas, Offset(cloud2X, size.height * 0.46), 0.9, 0.45);

    // 3. Draw Floating Bubbles, Stars and their pop effects
    final fillPaint = Paint()..style = PaintingStyle.fill;

    for (var p in particles) {
      double y = (p.yStart - (t * p.speed)) * size.height;
      if (y < -30) {
        y += size.height + 60;
      } else if (y > size.height + 30) {
        y -= size.height + 60;
      }

      double x = p.x * size.width;
      final radius = p.size / 2;

      if (p.popped) {
        // Draw popping burst lines animation
        if (p.popProgress < 1.0) {
          final sparkPaint = Paint()
            ..color = p.color.withValues(alpha: 1.0 - p.popProgress)
            ..strokeWidth = 2.0
            ..style = PaintingStyle.stroke;
          final burstRadius = radius * (1.0 + p.popProgress * 1.5);
          for (int i = 0; i < 6; i++) {
            final angle = i * math.pi / 3;
            canvas.drawLine(
              Offset(x + math.cos(angle) * radius, y + math.sin(angle) * radius),
              Offset(x + math.cos(angle) * burstRadius, y + math.sin(angle) * burstRadius),
              sparkPaint,
            );
          }
          p.popProgress += 0.08;
          if (p.popProgress >= 1.0) {
            p.reset();
          }
        }
      } else {
        if (p.type == ParticleType.bubble) {
          fillPaint.color = p.color.withValues(alpha: 0.25);
          canvas.drawCircle(Offset(x, y), radius, fillPaint);
          
          final strokePaint = Paint()
            ..color = p.color.withValues(alpha: 0.5)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5;
          canvas.drawCircle(Offset(x, y), radius, strokePaint);

          fillPaint.color = Colors.white.withValues(alpha: 0.7);
          canvas.drawCircle(Offset(x - radius * 0.35, y - radius * 0.35), radius * 0.18, fillPaint);
        } else {
          fillPaint.color = p.color.withValues(alpha: 0.45);
          _drawStar(canvas, Offset(x, y), p.size, fillPaint);
        }
      }
    }

    // 4. Draw rolling hills & flowers
    final backHillPaint = Paint()
      ..color = const Color(0xFFA5D6A7).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    final backPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height - 40)
      ..quadraticBezierTo(size.width * 0.45, size.height - 75, size.width, size.height - 35)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(backPath, backHillPaint);

    final frontHillPaint = Paint()
      ..color = const Color(0xFFC8E6C9)
      ..style = PaintingStyle.fill;
    final frontPath = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height - 20)
      ..quadraticBezierTo(size.width * 0.65, size.height - 50, size.width, size.height - 15)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(frontPath, frontHillPaint);

    _drawFlowers(canvas, size);
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
