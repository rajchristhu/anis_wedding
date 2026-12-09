import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// A one-shot burst of gold and rose confetti driven by [progress] (0 → 1).
class ConfettiBurst extends StatelessWidget {
  /// Creates a burst.
  const ConfettiBurst({required this.progress, this.seed = 7, super.key});

  /// Animation from 0 (start) to 1 (finished).
  final Animation<double> progress;

  /// Seed so each burst looks different.
  final int seed;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.infinite,
          painter: _ConfettiPainter(progress, _Bit.generate(seed)),
        ),
      ),
    );
  }
}

class _Bit {
  const _Bit(
    this.angle,
    this.speed,
    this.spin,
    this.color,
    this.size,
    this.round,
  );

  final double angle;
  final double speed;
  final double spin;
  final Color color;
  final double size;
  final bool round;

  static List<_Bit> generate(int seed) {
    final r = math.Random(seed);
    const colors = [
      Palette.gold,
      Palette.champagne,
      Palette.rose,
      Palette.blush,
      Palette.goldDeep,
    ];
    return List.generate(70, (i) {
      return _Bit(
        -math.pi / 2 + (r.nextDouble() - 0.5) * math.pi * 1.6,
        260 + r.nextDouble() * 420,
        (r.nextDouble() - 0.5) * 18,
        colors[r.nextInt(colors.length)],
        4 + r.nextDouble() * 6,
        r.nextBool(),
      );
    });
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress, this.bits) : super(repaint: progress);

  final Animation<double> progress;
  final List<_Bit> bits;
  final Paint _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    if (t == 0 || t == 1) {
      return;
    }
    final seconds = t * 2.4;
    final origin = size.center(Offset.zero);
    final fade = (1 - t).clamp(0.0, 1.0);
    for (final b in bits) {
      final dx = math.cos(b.angle) * b.speed * seconds;
      final dy =
          math.sin(b.angle) * b.speed * seconds + 420 * seconds * seconds;
      _paint.color = b.color.withValues(alpha: fade);
      canvas
        ..save()
        ..translate(origin.dx + dx, origin.dy + dy)
        ..rotate(b.spin * seconds);
      if (b.round) {
        canvas.drawCircle(Offset.zero, b.size / 2, _paint);
      } else {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: b.size,
            height: b.size * 0.45,
          ),
          _paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
