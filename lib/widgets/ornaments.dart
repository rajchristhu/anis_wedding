import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

Paint _goldStroke(Rect bounds, double width) => Paint()
  ..shader = Palette.goldFoil.createShader(bounds)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

Paint _goldFill(Rect bounds) => Paint()
  ..shader = Palette.goldFoil.createShader(bounds)
  ..style = PaintingStyle.fill;

/// A symmetrical gold scroll-work divider with a rose at its centre.
class GoldFlourish extends StatelessWidget {
  /// Creates a divider of the given [width].
  const GoldFlourish({this.width = 260, super.key});

  /// Total width of the divider.
  final double width;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size(width, width * 0.18),
        painter: const _FlourishPainter(),
      ),
    );
  }
}

class _FlourishPainter extends CustomPainter {
  const _FlourishPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final h = size.height;
    final stroke = _goldStroke(rect, math.max(1.2, size.width / 220));
    final fill = _goldFill(rect);

    for (final dir in [-1.0, 1.0]) {
      final path = Path()
        ..moveTo(cx + dir * h * 0.55, cy)
        ..cubicTo(
          cx + dir * size.width * 0.14,
          cy - h * 0.55,
          cx + dir * size.width * 0.26,
          cy + h * 0.5,
          cx + dir * size.width * 0.36,
          cy,
        )
        ..cubicTo(
          cx + dir * size.width * 0.41,
          cy - h * 0.3,
          cx + dir * size.width * 0.45,
          cy - h * 0.1,
          cx + dir * size.width * 0.49,
          cy,
        );
      canvas.drawPath(path, stroke);
      // Inner curl.
      final curl = Path()
        ..moveTo(cx + dir * size.width * 0.2, cy + h * 0.05)
        ..quadraticBezierTo(
          cx + dir * size.width * 0.24,
          cy - h * 0.42,
          cx + dir * size.width * 0.29,
          cy - h * 0.12,
        );
      canvas.drawPath(curl, stroke);
      canvas
        ..drawCircle(
          Offset(cx + dir * size.width * 0.29, cy - h * 0.12),
          h * 0.05,
          fill,
        )
        ..drawCircle(Offset(cx + dir * size.width * 0.495, cy), h * 0.06, fill);
      // Leaves.
      for (final f in [0.12, 0.31]) {
        final base = Offset(cx + dir * size.width * f, cy);
        final leaf = Path()
          ..moveTo(base.dx, base.dy)
          ..quadraticBezierTo(
            base.dx + dir * h * 0.25,
            base.dy - h * 0.45,
            base.dx + dir * h * 0.5,
            base.dy - h * 0.35,
          )
          ..quadraticBezierTo(
            base.dx + dir * h * 0.25,
            base.dy - h * 0.05,
            base.dx,
            base.dy,
          );
        canvas.drawPath(leaf, fill);
      }
    }
    // Centre rose: layered petals.
    final rosePaint = Paint()..color = Palette.rose;
    final roseDark = Paint()..color = Palette.wine;
    for (var i = 0; i < 6; i++) {
      final a = i * math.pi / 3;
      canvas.drawCircle(
        Offset(cx + math.cos(a) * h * 0.2, cy + math.sin(a) * h * 0.2),
        h * 0.2,
        i.isEven ? rosePaint : roseDark,
      );
    }
    canvas
      ..drawCircle(Offset(cx, cy), h * 0.22, roseDark)
      ..drawCircle(Offset(cx, cy), h * 0.13, rosePaint)
      ..drawCircle(Offset(cx, cy), h * 0.42, _goldStroke(rect, 1.2));
  }

  @override
  bool shouldRepaint(_FlourishPainter oldDelegate) => false;
}

/// A gold corner ornament; [quarterTurns] rotates it into each corner.
class GoldCorner extends StatelessWidget {
  /// Creates a corner ornament.
  const GoldCorner({this.size = 70, this.quarterTurns = 0, super.key});

  /// Width and height of the ornament.
  final double size;

  /// Clockwise quarter turns from top-left.
  final int quarterTurns;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: RotatedBox(
        quarterTurns: quarterTurns,
        child: CustomPaint(
          size: Size.square(size),
          painter: const _CornerPainter(),
        ),
      ),
    );
  }
}

class _CornerPainter extends CustomPainter {
  const _CornerPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final rect = Offset.zero & size;
    final stroke = _goldStroke(rect, 1.6);
    final fill = _goldFill(rect);
    canvas
      ..drawPath(
        Path()
          ..moveTo(s * 0.06, s * 0.95)
          ..lineTo(s * 0.06, s * 0.2)
          ..quadraticBezierTo(s * 0.06, s * 0.06, s * 0.2, s * 0.06)
          ..lineTo(s * 0.95, s * 0.06),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(s * 0.14, s * 0.7)
          ..cubicTo(s * 0.14, s * 0.3, s * 0.3, s * 0.14, s * 0.7, s * 0.14),
        stroke,
      )
      ..drawPath(
        Path()
          ..moveTo(s * 0.22, s * 0.45)
          ..cubicTo(s * 0.22, s * 0.22, s * 0.45, s * 0.22, s * 0.36, s * 0.36)
          ..cubicTo(s * 0.3, s * 0.42, s * 0.26, s * 0.3, s * 0.32, s * 0.3),
        stroke,
      )
      ..drawCircle(Offset(s * 0.06, s * 0.06), s * 0.05, fill)
      ..drawCircle(Offset(s * 0.7, s * 0.14), s * 0.03, fill)
      ..drawCircle(Offset(s * 0.14, s * 0.7), s * 0.03, fill);
  }

  @override
  bool shouldRepaint(_CornerPainter oldDelegate) => false;
}

/// Paints a faint damask pattern over a deep maroon radial glow.
class DamaskBackground extends StatelessWidget {
  /// Creates the page background.
  const DamaskBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const RepaintBoundary(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.3),
            radius: 1.2,
            colors: [Palette.wine, Palette.maroon, Palette.night],
            stops: [0, 0.55, 1],
          ),
        ),
        child: CustomPaint(painter: _DamaskPainter(), size: Size.infinite),
      ),
    );
  }
}

class _DamaskPainter extends CustomPainter {
  const _DamaskPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const tile = 90.0;
    final paint = Paint()
      ..color = const Color(0x12E8C77A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final dot = Paint()..color = const Color(0x14E8C77A);
    final motif = Path();
    // A quatrefoil with a diamond, drawn once and translated.
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      motif.addOval(
        Rect.fromCircle(
          center: Offset(math.cos(a) * 11, math.sin(a) * 11),
          radius: 9,
        ),
      );
    }
    motif
      ..moveTo(0, -26)
      ..lineTo(8, 0)
      ..lineTo(0, 26)
      ..lineTo(-8, 0)
      ..close();
    for (var y = 0.0, row = 0; y < size.height + tile; y += tile, row++) {
      final offsetX = row.isEven ? 0.0 : tile / 2;
      for (var x = -tile / 2; x < size.width + tile; x += tile) {
        canvas.drawPath(motif.shift(Offset(x + offsetX, y)), paint);
        canvas.drawCircle(Offset(x + offsetX + tile / 2, y), 2, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_DamaskPainter oldDelegate) => false;
}
