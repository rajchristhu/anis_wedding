import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// Rose petals and gold sparkles drifting down over the page.
///
/// Every particle's position is a pure function of time, so painting
/// allocates nothing per frame.
class PetalRain extends StatefulWidget {
  /// Creates the overlay with [count] particles.
  const PetalRain({this.count = 26, super.key});

  /// Number of particles.
  final int count;

  @override
  State<PetalRain> createState() => _PetalRainState();
}

class _PetalRainState extends State<PetalRain>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    // One long cycle; particles use their own speeds within it.
    duration: const Duration(minutes: 10),
  );
  late final List<_Particle> _particles = _Particle.generate(widget.count);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: CustomPaint(
            size: Size.infinite,
            painter: _PetalPainter(_clock, _particles),
          ),
        ),
      ),
    );
  }
}

class _Particle {
  _Particle({
    required this.x,
    required this.phase,
    required this.speed,
    required this.size,
    required this.sway,
    required this.spin,
    required this.color,
    required this.sparkle,
  });

  final double x;
  final double phase;
  final double speed;
  final double size;
  final double sway;
  final double spin;
  final Color color;
  final bool sparkle;

  static List<_Particle> generate(int count) {
    final random = math.Random(24122026);
    const petalColors = [
      Palette.rose,
      Color(0xFFE88A9C),
      Color(0xFF9E1B32),
      Palette.blush,
    ];
    return List.generate(count, (i) {
      final sparkle = i % 3 == 0;
      return _Particle(
        x: random.nextDouble(),
        phase: random.nextDouble(),
        speed: 0.035 + random.nextDouble() * 0.05,
        size: sparkle
            ? 2 + random.nextDouble() * 3
            : 9 + random.nextDouble() * 9,
        sway: 20 + random.nextDouble() * 40,
        spin: (random.nextDouble() - 0.5) * 4,
        color: petalColors[random.nextInt(petalColors.length)],
        sparkle: sparkle,
      );
    });
  }
}

class _PetalPainter extends CustomPainter {
  _PetalPainter(this.clock, this.particles) : super(repaint: clock);

  final Animation<double> clock;
  final List<_Particle> particles;
  final Paint _paint = Paint();
  final Path _petal = Path()
    ..moveTo(0, -1)
    ..cubicTo(0.9, -0.6, 0.7, 0.7, 0, 1)
    ..cubicTo(-0.7, 0.7, -0.9, -0.6, 0, -1)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final seconds = clock.value * 600;
    for (final p in particles) {
      final progress = (p.phase + seconds * p.speed / 10) % 1.0;
      final y = -40 + progress * (size.height + 80);
      final x =
          p.x * size.width + math.sin(seconds * 0.6 + p.phase * 10) * p.sway;
      if (p.sparkle) {
        final twinkle = 0.4 + 0.6 * math.sin(seconds * 3 + p.phase * 20).abs();
        _paint.color = Palette.champagne.withValues(alpha: twinkle * 0.9);
        canvas.drawCircle(Offset(x, y), p.size * 0.5, _paint);
        _paint.color = Palette.gold.withValues(alpha: twinkle * 0.25);
        canvas.drawCircle(Offset(x, y), p.size * 1.6, _paint);
        continue;
      }
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(seconds * p.spin * 0.5 + p.phase * 6)
        // Flip on one axis to fake a 3D tumble.
        ..scale(
          p.size * (0.35 + 0.65 * math.cos(seconds * p.spin).abs()),
          p.size,
        );
      _paint.color = p.color.withValues(alpha: 0.75);
      canvas
        ..drawPath(_petal, _paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_PetalPainter oldDelegate) => false;
}
