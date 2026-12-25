import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'fireworks_controller.dart';

class FireworksStage extends StatefulWidget {
  const FireworksStage({super.key, required this.controller});

  final FireworksController controller;

  @override
  State<FireworksStage> createState() => FireworksStageState();
}

class FireworksStageState extends State<FireworksStage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<int> _frame = ValueNotifier<int>(0);
  final math.Random _random = math.Random();
  final List<_Firework> _fireworks = <_Firework>[];
  final List<_PendingLaunch> _pending = <_PendingLaunch>[];
  final List<_Star> _stars = <_Star>[];

  Size _size = Size.zero;
  double _clock = 0;
  Duration _lastTick = Duration.zero;
  bool _hasLaunched = false;

  @override
  void initState() {
    super.initState();
    final math.Random starRandom = math.Random(2024);
    for (int i = 0; i < 42; i++) {
      _stars.add(
        _Star(
          x: starRandom.nextDouble(),
          y: starRandom.nextDouble() * 0.82,
          radius: 0.7 + starRandom.nextDouble() * 1.3,
          baseAlpha: 0.25 + starRandom.nextDouble() * 0.5,
          speed: 1.2 + starRandom.nextDouble() * 2.4,
          phase: starRandom.nextDouble() * math.pi * 2,
        ),
      );
    }
    _ticker = createTicker(_onTick);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  void _ensureTicker() {
    if (_ticker.isActive) return;
    _lastTick = Duration.zero;
    _ticker.start();
  }

  void launchShow() {
    if (_size.isEmpty) return;
    _markLaunched();
    const List<double> delays = <double>[0.0, 0.2, 0.42, 0.66, 0.9, 1.16];
    for (final double delay in delays) {
      _pending.add(
        _PendingLaunch(
          delay: delay,
          target: Offset(
            _size.width * (0.18 + _random.nextDouble() * 0.64),
            _size.height * (0.18 + _random.nextDouble() * 0.4),
          ),
        ),
      );
    }
    _ensureTicker();
  }

  void launchSingle({int? colorIndexOverride}) {
    if (_size.isEmpty) return;
    _markLaunched();
    _spawn(
      Offset(
        _size.width * (0.2 + _random.nextDouble() * 0.6),
        _size.height * (0.2 + _random.nextDouble() * 0.36),
      ),
      colorIndexOverride ?? widget.controller.pickColorIndex(_random),
    );
  }

  void _markLaunched() {
    if (_hasLaunched) return;
    setState(() => _hasLaunched = true);
  }

  void _handleTap(Offset position) {
    if (_size.isEmpty) return;
    HapticFeedback.lightImpact();
    _markLaunched();
    _spawn(
      Offset(
        position.dx.clamp(10.0, _size.width - 10.0),
        position.dy.clamp(10.0, _size.height - 10.0),
      ),
      widget.controller.pickColorIndex(_random),
    );
  }

  void _spawn(Offset target, int colorIndex) {
    final FireworkColor entry = kFireworkColors[colorIndex];
    final Offset start = Offset(target.dx, _size.height + 12);
    _fireworks.add(
      _Firework(
        color: entry.color,
        start: start,
        target: target,
        rocketDuration:
            (0.28 + (start - target).distance / 1400).clamp(0.3, 0.7),
        particles: _buildParticles(target, entry.color),
        flashRadius: 30 + _random.nextDouble() * 16,
      ),
    );
    if (_fireworks.length > 16) {
      _fireworks.removeAt(0);
    }
    widget.controller.recordLaunch(colorIndex);
    _ensureTicker();
  }

  List<_Particle> _buildParticles(Offset at, Color base) {
    final Color light = Color.lerp(base, Colors.white, 0.6) ?? Colors.white;
    final int count = 46 + _random.nextInt(18);
    final List<_Particle> particles = <_Particle>[];
    for (int i = 0; i < count; i++) {
      final bool onRing = i.isEven;
      final double angle = onRing
          ? (i / count) * math.pi * 2 + (_random.nextDouble() - 0.5) * 0.22
          : _random.nextDouble() * math.pi * 2;
      final double speed = onRing
          ? 92 + _random.nextDouble() * 92
          : 12 + _random.nextDouble() * 58;
      final bool bright = _random.nextDouble() < 0.3;
      particles.add(
        _Particle(
          position: at,
          velocity: Offset(math.cos(angle), math.sin(angle)) * speed +
              const Offset(0, -12),
          color: bright ? light : base,
          life: 0.95 + _random.nextDouble() * 0.6,
          size: (onRing ? 2.4 : 1.9) + _random.nextDouble() * 1.4,
          twinkleSpeed: 14 + _random.nextDouble() * 22,
          twinklePhase: _random.nextDouble() * math.pi * 2,
        ),
      );
    }
    return particles;
  }

  void _onTick(Duration elapsed) {
    final double dt =
        ((elapsed - _lastTick).inMicroseconds / 1000000).clamp(0.0, 0.05);
    _lastTick = elapsed;
    if (dt <= 0) return;
    _clock += dt;

    for (int i = _pending.length - 1; i >= 0; i--) {
      final _PendingLaunch pending = _pending[i];
      pending.remaining -= dt;
      if (pending.remaining <= 0) {
        _pending.removeAt(i);
        _spawn(pending.target, widget.controller.pickColorIndex(_random));
      }
    }

    for (int i = _fireworks.length - 1; i >= 0; i--) {
      final _Firework firework = _fireworks[i];
      firework.update(dt);
      if (firework.isFinished) {
        _fireworks.removeAt(i);
      }
    }

    _frame.value++;

    if (_fireworks.isEmpty && _pending.isEmpty) {
      _ticker.stop();
    }
  }

  void paintSky(Canvas canvas, Size size) {
    final Paint paint = Paint();

    for (final _Star star in _stars) {
      final double twinkle = 0.62 + 0.38 * math.sin(_clock * star.speed + star.phase);
      paint
        ..color = Colors.white.withValues(
          alpha: (star.baseAlpha * twinkle).clamp(0.0, 1.0),
        )
        ..maskFilter = null
        ..blendMode = BlendMode.srcOver;
      canvas.drawCircle(
        Offset(star.x * size.width, star.y * size.height),
        star.radius,
        paint,
      );
    }

    for (final _Firework firework in _fireworks) {
      if (!firework.exploded) {
        _paintRocket(canvas, paint, firework);
      } else {
        _paintBurst(canvas, paint, firework);
      }
    }
  }

  void _paintRocket(Canvas canvas, Paint paint, _Firework firework) {
    final double u = (firework.age / firework.rocketDuration).clamp(0.0, 1.0);
    final double eased = 1 - (1 - u) * (1 - u);
    final Offset head = Offset.lerp(firework.start, firework.target, eased)!;
    final Color trailColor =
        Color.lerp(firework.color, Colors.white, 0.35) ?? firework.color;

    for (int k = 5; k >= 1; k--) {
      final double tu = (eased - k * 0.035).clamp(0.0, 1.0);
      final Offset tail = Offset.lerp(firework.start, firework.target, tu)!;
      final double fade = 1 - k / 6;
      paint
        ..color = trailColor.withValues(alpha: 0.3 * fade)
        ..blendMode = BlendMode.plus
        ..maskFilter = null;
      canvas.drawCircle(tail, 3.2 * fade + 0.8, paint);
    }

    paint
      ..color = firework.color.withValues(alpha: 0.34)
      ..blendMode = BlendMode.plus
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(head, 11, paint);

    paint
      ..maskFilter = null
      ..color = Colors.white
      ..blendMode = BlendMode.plus;
    canvas.drawCircle(head, 4.2, paint);

    paint
      ..blendMode = BlendMode.srcOver
      ..color = Color.lerp(firework.color, Colors.white, 0.4) ??
          firework.color;
    canvas.drawCircle(head, 2.4, paint);
  }

  void _paintBurst(Canvas canvas, Paint paint, _Firework firework) {
    const double flashLife = 0.3;
    if (firework.explodeAge < flashLife) {
      final double t = firework.explodeAge / flashLife;
      final double fade = 1 - t;
      final double radius =
          firework.flashRadius * (0.35 + 0.9 * Curves.easeOut.transform(t));

      paint
        ..color = (Color.lerp(firework.color, Colors.white, 0.5) ??
                Colors.white)
            .withValues(alpha: 0.55 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5 + 4 * fade
        ..blendMode = BlendMode.plus
        ..maskFilter = null;
      canvas.drawCircle(firework.target, radius, paint);

      paint
        ..style = PaintingStyle.fill
        ..color = (Color.lerp(firework.color, Colors.white, 0.75) ??
                Colors.white)
            .withValues(alpha: 0.5 * fade)
        ..blendMode = BlendMode.plus
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(firework.target, radius * 0.62, paint);
      paint.maskFilter = null;
    }

    for (final _Particle particle in firework.particles) {
      if (particle.age >= particle.life) continue;
      final double fade = particle.alpha;
      final double radius = particle.size * (1 - 0.55 * particle.progress);

      paint
        ..style = PaintingStyle.fill
        ..maskFilter = null
        ..blendMode = BlendMode.plus
        ..color = particle.color.withValues(alpha: 0.22 * fade);
      canvas.drawCircle(particle.position, radius * 3.2, paint);

      paint.color = particle.color.withValues(alpha: fade);
      canvas.drawCircle(particle.position, radius, paint);
    }
    paint.blendMode = BlendMode.srcOver;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        _size = Size(constraints.maxWidth, constraints.maxHeight);
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: const Color(0xFF0B0B2A).withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Color(0xFF060A1E),
                        Color(0xFF101438),
                        Color(0xFF1D1440),
                      ],
                      stops: <double>[0.0, 0.58, 1.0],
                    ),
                  ),
                ),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (TapDownDetails details) =>
                      _handleTap(details.localPosition),
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _SkyPainter(frame: _frame, stage: this),
                    ),
                  ),
                ),
                IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _hasLaunched ? 0 : 1,
                    duration: const Duration(milliseconds: 350),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.08),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.16),
                                ),
                              ),
                              child: const Icon(
                                Icons.touch_app,
                                color: Colors.white,
                                size: 30,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'المس السماء لإطلاق الألعاب النارية',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'كل لمسة تضيء السماء بانفجار جديد',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.72),
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.frame, required this.stage})
      : super(repaint: frame);

  final ValueNotifier<int> frame;
  final FireworksStageState stage;

  @override
  void paint(Canvas canvas, Size size) {
    stage.paintSky(canvas, size);
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) => false;
}

class _Star {
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.baseAlpha,
    required this.speed,
    required this.phase,
  });

  final double x;
  final double y;
  final double radius;
  final double baseAlpha;
  final double speed;
  final double phase;
}

class _PendingLaunch {
  _PendingLaunch({required double delay, required this.target})
      : remaining = delay;

  final Offset target;
  double remaining;
}

class _Firework {
  _Firework({
    required this.color,
    required this.start,
    required this.target,
    required this.rocketDuration,
    required this.particles,
    required this.flashRadius,
  });

  final Color color;
  final Offset start;
  final Offset target;
  final double rocketDuration;
  final List<_Particle> particles;
  final double flashRadius;

  double age = 0;
  double explodeAge = 0;
  bool exploded = false;

  late final double _maxLife = particles.fold<double>(
    0,
    (double longest, _Particle particle) =>
        math.max(longest, particle.life),
  );

  bool get isFinished => exploded && explodeAge > _maxLife + 0.05;

  void update(double dt) {
    if (!exploded) {
      age += dt;
      final double leftover = age - rocketDuration;
      if (leftover >= 0) {
        exploded = true;
        explodeAge = leftover;
        if (leftover > 0) _advanceParticles(leftover);
      }
    } else {
      explodeAge += dt;
      _advanceParticles(dt);
    }
  }

  void _advanceParticles(double dt) {
    for (final _Particle particle in particles) {
      particle.update(dt);
    }
  }
}

class _Particle {
  _Particle({
    required this.position,
    required this.velocity,
    required this.color,
    required this.life,
    required this.size,
    required this.twinkleSpeed,
    required this.twinklePhase,
  });

  Offset position;
  Offset velocity;
  final Color color;
  final double life;
  final double size;
  final double twinkleSpeed;
  final double twinklePhase;

  double age = 0;

  double get progress => (age / life).clamp(0.0, 1.0);

  double get alpha {
    final double base = math.pow(1 - progress, 1.35).toDouble();
    final double twinkle =
        0.72 + 0.28 * math.sin(age * twinkleSpeed + twinklePhase);
    return (base * twinkle).clamp(0.0, 1.0);
  }

  void update(double dt) {
    age += dt;
    final double drag = math.exp(-1.9 * dt);
    velocity = Offset(
      velocity.dx * drag,
      velocity.dy * drag + 135 * dt,
    );
    position += velocity * dt;
  }
}
