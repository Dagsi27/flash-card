import 'dart:math';
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class GoalCelebrationOverlay extends StatefulWidget {
  final int triggerToken;
  final int streakCount;
  final int dailyGoal;
  final Widget child;

  const GoalCelebrationOverlay({
    super.key,
    required this.triggerToken,
    required this.streakCount,
    required this.dailyGoal,
    required this.child,
  });

  @override
  State<GoalCelebrationOverlay> createState() => _GoalCelebrationOverlayState();
}

class _GoalCelebrationOverlayState extends State<GoalCelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  List<_ConfettiParticle> _particles = const [];
  bool _isShowing = false;

  static const _palette = [
    Color(0xFFE29334),
    Color(0xFF234B36),
    Color(0xFF4CAF50),
    Color(0xFFE91E63),
    Color(0xFF2196F3),
    Color(0xFFFFC107),
    Color(0xFF9C27B0),
    Color(0xFF00BCD4),
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _isShowing = false);
        }
      });
  }

  @override
  void didUpdateWidget(covariant GoalCelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerToken > oldWidget.triggerToken) {
      _startCelebration();
    }
  }

  void _startCelebration() {
    final rng = Random();
    final list = <_ConfettiParticle>[];

    for (var i = 0; i < 90; i++) {
      final fromLeft = i.isEven;
      final startX = fromLeft ? 0.0 : 1.0;
      final startY = 0.25 + rng.nextDouble() * 0.45;
      final speedX = (0.28 + rng.nextDouble() * 0.65) * (fromLeft ? 1 : -1);
      final speedY = -(0.45 + rng.nextDouble() * 0.75);
      list.add(
        _ConfettiParticle(
          startX: startX,
          startY: startY,
          vx: speedX,
          vy: speedY,
          gravity: 1.25 + rng.nextDouble() * 0.55,
          color: _palette[rng.nextInt(_palette.length)],
          width: 7 + rng.nextDouble() * 6,
          height: 5 + rng.nextDouble() * 5,
          rotationSpeed: (rng.nextDouble() - 0.5) * 14,
          initialAngle: rng.nextDouble() * pi * 2,
          isCircle: rng.nextBool(),
        ),
      );
    }

    setState(() {
      _particles = list;
      _isShowing = true;
    });
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _streakLabel(int streak) {
    if (streak == 1) {
      return '1 dzień z rzędu';
    }
    return '$streak dni z rzędu';
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (_isShowing)
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final t = _controller.value;
                  final cardOpacity = t < 0.12
                      ? (t / 0.12).clamp(0.0, 1.0)
                      : (t > 0.82 ? ((1.0 - t) / 0.18).clamp(0.0, 1.0) : 1.0);
                  final cardScale = t < 0.15
                      ? 0.85 + 0.15 * Curves.easeOutBack.transform(t / 0.15)
                      : 1.0;

                  return Stack(
                    children: [
                      CustomPaint(
                        size: Size.infinite,
                        painter: _ConfettiPainter(
                          particles: _particles,
                          progress: t,
                        ),
                      ),
                      Align(
                        alignment: const Alignment(0, -0.15),
                        child: Opacity(
                          opacity: cardOpacity,
                          child: Transform.scale(
                            scale: cardScale,
                            child: Container(
                              margin: const EdgeInsets.symmetric(horizontal: 28),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 20,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.25),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.14),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: AppColors.accent.withValues(alpha: 0.16),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.local_fire_department_rounded,
                                      size: 34,
                                      color: AppColors.accent,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    'Cel dzienny osiągnięty!',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.headlineMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Powtórzono ${widget.dailyGoal} fiszek dzisiaj',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.local_fire_department_rounded,
                                          size: 18,
                                          color: AppColors.accent,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Aktualny streak: ${_streakLabel(widget.streakCount)}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .labelMedium
                                              ?.copyWith(
                                                color: AppColors.onPrimary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

class _ConfettiParticle {
  final double startX;
  final double startY;
  final double vx;
  final double vy;
  final double gravity;
  final Color color;
  final double width;
  final double height;
  final double rotationSpeed;
  final double initialAngle;
  final bool isCircle;

  const _ConfettiParticle({
    required this.startX,
    required this.startY,
    required this.vx,
    required this.vy,
    required this.gravity,
    required this.color,
    required this.width,
    required this.height,
    required this.rotationSpeed,
    required this.initialAngle,
    required this.isCircle,
  });
}

class _ConfettiPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final double progress;

  const _ConfettiPainter({
    required this.particles,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final fade = progress > 0.72
        ? ((1.0 - progress) / 0.28).clamp(0.0, 1.0)
        : 1.0;

    for (final p in particles) {
      final x = (p.startX + p.vx * progress) * size.width;
      final y =
          (p.startY + p.vy * progress + 0.5 * p.gravity * progress * progress) *
              size.height;

      if (y > size.height + 20 || x < -20 || x > size.width + 20) {
        continue;
      }

      paint.color = p.color.withValues(alpha: fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.initialAngle + p.rotationSpeed * progress);
      if (p.isCircle) {
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.width,
            height: p.height,
          ),
          paint,
        );
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: p.width,
              height: p.height,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
