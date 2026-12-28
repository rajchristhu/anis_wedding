import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wedding_details.dart';
import '../theme/palette.dart';
import '../widgets/common.dart';
import '../widgets/confetti.dart';
import '../widgets/reveal.dart';

/// A heart of gold foil that guests scratch away to discover the date.
class ScratchSection extends StatelessWidget {
  /// Creates the section.
  const ScratchSection({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      child: Column(
        children: [
          SectionHeader(title: 'Scratch to Reveal'),
          SizedBox(height: 26),
          Reveal(style: RevealStyle.zoom, child: _ScratchHeart()),
        ],
      ),
    );
  }
}

Path _heartPath(Size s) {
  final w = s.width;
  final h = s.height;
  return Path()
    ..moveTo(w / 2, h * 0.28)
    ..cubicTo(w * 0.5, h * 0.12, w * 0.32, 0, w * 0.2, h * 0.02)
    ..cubicTo(w * 0.02, h * 0.06, -w * 0.02, h * 0.3, w * 0.04, h * 0.45)
    ..cubicTo(w * 0.12, h * 0.66, w * 0.36, h * 0.8, w / 2, h)
    ..cubicTo(w * 0.64, h * 0.8, w * 0.88, h * 0.66, w * 0.96, h * 0.45)
    ..cubicTo(w * 1.02, h * 0.3, w * 0.98, h * 0.06, w * 0.8, h * 0.02)
    ..cubicTo(w * 0.68, 0, w * 0.5, h * 0.12, w / 2, h * 0.28)
    ..close();
}

class _ScratchHeart extends StatefulWidget {
  const _ScratchHeart();

  @override
  State<_ScratchHeart> createState() => _ScratchHeartState();
}

class _ScratchHeartState extends State<_ScratchHeart>
    with TickerProviderStateMixin {
  static const _grid = 24;
  static const _brush = 26.0;
  static const _size = Size(300, 270);

  final List<Offset?> _strokes = [];
  final Set<int> _scratchedCells = {};
  late final int _cellsInHeart;
  late final AnimationController _clear = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final AnimationController _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..repeat(reverse: true);
  late final Path _heart = _heartPath(_size);
  bool _revealed = false;

  @override
  void initState() {
    super.initState();
    var count = 0;
    for (var i = 0; i < _grid * _grid; i++) {
      if (_heart.contains(_cellCenter(i))) {
        count++;
      }
    }
    _cellsInHeart = count;
  }

  Offset _cellCenter(int i) => Offset(
    (i % _grid + 0.5) * _size.width / _grid,
    (i ~/ _grid + 0.5) * _size.height / _grid,
  );

  @override
  void dispose() {
    _clear.dispose();
    _confetti.dispose();
    _pulse.dispose();
    super.dispose();
  }

  void _scratch(Offset p) {
    if (_revealed) {
      return;
    }
    setState(() => _strokes.add(p));
    final cw = _size.width / _grid;
    final ch = _size.height / _grid;
    final minX = ((p.dx - _brush) / cw).floor().clamp(0, _grid - 1);
    final maxX = ((p.dx + _brush) / cw).floor().clamp(0, _grid - 1);
    final minY = ((p.dy - _brush) / ch).floor().clamp(0, _grid - 1);
    final maxY = ((p.dy + _brush) / ch).floor().clamp(0, _grid - 1);
    for (var y = minY; y <= maxY; y++) {
      for (var x = minX; x <= maxX; x++) {
        final i = y * _grid + x;
        if ((_cellCenter(i) - p).distance <= _brush &&
            _heart.contains(_cellCenter(i))) {
          _scratchedCells.add(i);
        }
      }
    }
    if (_scratchedCells.length / _cellsInHeart > 0.45) {
      _reveal();
    }
  }

  void _reveal() {
    if (_revealed) {
      return;
    }
    _revealed = true;
    HapticFeedback.heavyImpact();
    _pulse.stop();
    _clear.forward();
    _confetti.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: _size.width + 120,
          height: _size.height + 60,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              SizedBox.fromSize(
                size: _size,
                child: Stack(
                  children: [
                    const Positioned.fill(child: _HiddenDate()),
                    Positioned.fill(
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_clear, _pulse]),
                        builder: (context, _) {
                          if (_clear.isCompleted) {
                            return const SizedBox.shrink();
                          }
                          return Opacity(
                            opacity: 1 - _clear.value,
                            child: Transform.scale(
                              scale:
                                  1 + _clear.value * 0.3 + _pulse.value * 0.015,
                              child: _buildFoil(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                left: -60,
                right: -60,
                top: -120,
                bottom: -60,
                child: ConfettiBurst(progress: _confetti, seed: 24),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: _revealed
              ? GoldButton(
                  key: const ValueKey('again'),
                  label: 'Celebrate again',
                  icon: Icons.celebration,
                  outlined: true,
                  onPressed: () => _confetti.forward(from: 0),
                )
              : Semantics(
                  key: const ValueKey('reveal'),
                  child: GoldButton(
                    label: 'Reveal the date',
                    icon: Icons.auto_awesome,
                    outlined: true,
                    onPressed: _reveal,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildFoil() {
    // Claim pointer events eagerly so scratching never scrolls the page.
    return Semantics(
      label: 'Gold foil heart. Scratch it, or use the Reveal the date button.',
      child: RawGestureDetector(
        gestures: {
          EagerGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                EagerGestureRecognizer.new,
                (_) {},
              ),
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.precise,
          child: Listener(
            onPointerDown: (e) => _scratch(e.localPosition),
            onPointerMove: (e) => _scratch(e.localPosition),
            onPointerUp: (_) => _strokes.add(null),
            child: RepaintBoundary(
              child: CustomPaint(
                size: _size,
                painter: _FoilPainter(_strokes, _heart, _strokes.length),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HiddenDate extends StatelessWidget {
  const _HiddenDate();

  @override
  Widget build(BuildContext context) {
    return ClipPath(
      clipper: const _HeartClipper(),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            colors: [Color(0xFFFFF8EA), Color(0xFFF6E2C0), Color(0xFFE9C9A0)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 52, bottom: 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'SAVE THE DATE',
                style: TextStyles.caps.copyWith(
                  color: Palette.wine,
                  fontSize: 11,
                ),
              ),
              Text(
                Wedding.wedding.weekday,
                style: TextStyles.script.copyWith(
                  color: Palette.wine,
                  fontSize: 28,
                  height: 1.1,
                ),
              ),
              Text(
                '${Wedding.wedding.localDate.day}',
                style: TextStyle(
                  fontFamily: Fonts.caps,
                  fontSize: 52,
                  color: Palette.rose,
                  height: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '${Wedding.months[Wedding.wedding.localDate.month - 1]} '
                        '${Wedding.wedding.localDate.year}'
                    .toUpperCase(),
                style: TextStyles.caps.copyWith(
                  color: Palette.wine,
                  fontSize: 13,
                ),
              ),
              if (Wedding.wedding.hasTime) const SizedBox(height: 4),
              if (Wedding.wedding.hasTime)
                Text(
                  Wedding.wedding.timeLabel,
                  style: TextStyles.body.copyWith(
                    color: Palette.wine,
                    fontSize: 15,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeartClipper extends CustomClipper<Path> {
  const _HeartClipper();

  @override
  Path getClip(Size size) => _heartPath(size);

  @override
  bool shouldReclip(_HeartClipper oldClipper) => false;
}

class _FoilPainter extends CustomPainter {
  _FoilPainter(this.strokes, this.heart, this.version);

  final List<Offset?> strokes;
  final Path heart;
  final int version;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.saveLayer(rect, Paint());
    canvas.drawPath(
      heart,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          rect.bottomRight,
          const [
            Color(0xFF8A5E1A),
            Color(0xFFF8E9C4),
            Color(0xFFD4AA55),
            Color(0xFFFFF3CF),
            Color(0xFF9C6B1E),
          ],
          const [0, 0.3, 0.5, 0.7, 1],
        ),
    );
    // Fine sparkle texture on the foil.
    final speck = Paint()..color = const Color(0x55FFFFFF);
    final r = math.Random(3);
    for (var i = 0; i < 140; i++) {
      canvas.drawCircle(
        Offset(r.nextDouble() * size.width, r.nextDouble() * size.height),
        r.nextDouble() * 1.3,
        speck,
      );
    }
    canvas.drawPath(
      heart,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..color = const Color(0xFF7A5216),
    );
    final label = TextPainter(
      text: const TextSpan(
        text: 'Scratch here',
        style: TextStyle(
          fontFamily: Fonts.script,
          fontSize: 30,
          color: Color(0xFF6B1222),
          height: 1.1,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width);
    label.paint(
      canvas,
      Offset((size.width - label.width) / 2, size.height * 0.36),
    );
    final eraser = Paint()
      ..blendMode = BlendMode.clear
      ..strokeWidth = 52
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    Offset? prev;
    for (final p in strokes) {
      if (p != null) {
        canvas.drawLine(prev ?? p, p, eraser);
      }
      prev = p;
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FoilPainter oldDelegate) =>
      oldDelegate.version != version;
}
