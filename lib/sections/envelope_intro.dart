import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wedding_details.dart';
import '../theme/palette.dart';
import '../widgets/gold_text.dart';
import '../widgets/ornaments.dart';

/// The opening experience: a sealed royal door. Tapping the gold wax seal
/// breaks it, the doors swing open and velvet curtains part to reveal the
/// invitation underneath.
class EnvelopeIntro extends StatefulWidget {
  /// Creates the intro overlay.
  const EnvelopeIntro({
    required this.onOpening,
    required this.onRevealing,
    required this.onOpened,
    super.key,
  });

  /// Called the moment the guest taps the seal (start the music here).
  final VoidCallback onOpening;

  /// Called as the curtains start to part, so the page can begin its entrance.
  final VoidCallback onRevealing;

  /// Called once the curtains have fully parted.
  final VoidCallback onOpened;

  @override
  State<EnvelopeIntro> createState() => _EnvelopeIntroState();
}

class _EnvelopeIntroState extends State<EnvelopeIntro>
    with TickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 4200),
  );
  late final AnimationController _idle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..repeat(reverse: true);

  late final Animation<double> _seal = CurvedAnimation(
    parent: _open,
    curve: const Interval(0, 0.16, curve: Curves.easeInBack),
  );
  late final Animation<double> _doors = CurvedAnimation(
    parent: _open,
    curve: const Interval(0.12, 0.5, curve: Curves.easeInOutCubic),
  );
  late final Animation<double> _glow = CurvedAnimation(
    parent: _open,
    curve: const Interval(0.1, 0.6, curve: Curves.easeOut),
  );
  late final Animation<double> _curtains = CurvedAnimation(
    parent: _open,
    curve: const Interval(0.48, 0.92, curve: Curves.easeInOutCubic),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _open,
    curve: const Interval(0.86, 1, curve: Curves.easeOut),
  );

  bool _revealSent = false;

  @override
  void initState() {
    super.initState();
    _open.addListener(() {
      if (!_revealSent && _open.value >= 0.5) {
        _revealSent = true;
        widget.onRevealing();
      }
    });
    _open.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        widget.onOpened();
      }
    });
  }

  @override
  void dispose() {
    _open.dispose();
    _idle.dispose();
    super.dispose();
  }

  void _onTapSeal() {
    if (_open.isAnimating || _open.isCompleted) {
      return;
    }
    HapticFeedback.mediumImpact();
    widget.onOpening();
    if (MediaQuery.disableAnimationsOf(context)) {
      _open.value = 1;
      return;
    }
    _idle.stop();
    _open.forward();
  }

  // Derived animations for the parts of the intro. Each one drives a
  // transform or opacity over a cached (RepaintBoundary) child, so the
  // expensive painting happens once and every frame only moves layers.
  late final Animation<double> _visible = ReverseAnimation(_fade);
  late final Animation<double> _textOpacity = ReverseAnimation(
    CurvedAnimation(
      parent: _open,
      curve: const Interval(0, 0.1, curve: Curves.easeIn),
    ),
  );
  late final Animation<double> _hintPulse = _idle.drive(
    Tween<double>(begin: 0.55, end: 1),
  );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Tapping anywhere opens the invitation and blocks the page below.
      behavior: HitTestBehavior.opaque,
      onTap: _onTapSeal,
      child: FadeTransition(
        opacity: _visible,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            return Stack(
              fit: StackFit.expand,
              children: [
                _buildCurtain(w, left: true),
                _buildCurtain(w, left: false),
                const Align(
                  alignment: Alignment.topCenter,
                  child: RepaintBoundary(
                    child: SizedBox(
                      height: 46,
                      width: double.infinity,
                      child: CustomPaint(painter: _ValancePainter()),
                    ),
                  ),
                ),
                _buildGlow(),
                _buildDoor(w, left: true),
                _buildDoor(w, left: false),
                _buildSealAndText(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildGlow() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _glow,
        child: const RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 0.7,
                colors: [
                  Color(0xFFFFF4D6),
                  Color(0x66E8C77A),
                  Color(0x00E8C77A),
                ],
              ),
            ),
          ),
        ),
        builder: (context, child) {
          final t = _glow.value;
          if (t == 0 || t == 1) {
            return const SizedBox.shrink();
          }
          return Opacity(
            opacity: math.sin(t * math.pi).clamp(0.0, 1.0),
            child: Transform.scale(scale: 0.3 + t * 1.7, child: child),
          );
        },
      ),
    );
  }

  Widget _buildCurtain(double width, {required bool left}) {
    final align = left ? Alignment.centerLeft : Alignment.centerRight;
    return Align(
      alignment: align,
      child: AnimatedBuilder(
        animation: _curtains,
        child: RepaintBoundary(
          child: SizedBox(
            width: width / 2 + 2,
            height: double.infinity,
            child: CustomPaint(painter: _CurtainPainter(left: left)),
          ),
        ),
        builder: (context, child) {
          final t = _curtains.value;
          return Transform(
            alignment: align,
            transform: Matrix4.identity()
              ..translateByDouble((left ? -1 : 1) * width * 0.12 * t, 0, 0, 1)
              ..scaleByDouble(1 - 0.88 * t, 1, 1, 1),
            child: child,
          );
        },
      ),
    );
  }

  Widget _buildDoor(double width, {required bool left}) {
    final align = left ? Alignment.centerLeft : Alignment.centerRight;
    return Align(
      alignment: align,
      child: AnimatedBuilder(
        animation: _doors,
        child: SizedBox(
          width: width / 2 + 0.5,
          height: double.infinity,
          child: RepaintBoundary(child: _DoorPanel(left: left)),
        ),
        builder: (context, child) {
          final t = _doors.value;
          if (t >= 1) {
            return const SizedBox.shrink();
          }
          return Transform(
            alignment: align,
            // A flat 2D fold towards the outer edge. (A real 3D perspective
            // rotation caused a long one-off stall in browsers.)
            transform: Matrix4.diagonal3Values(
              math.cos(t * math.pi / 2),
              1 - 0.04 * math.sin(t * math.pi),
              1,
            ),
            child: Stack(
              children: [
                child!,
                // Darken as the door turns away from the light.
                if (t > 0)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Colors.black.withValues(alpha: t * 0.55),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSealAndText() {
    return Center(
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: FadeTransition(
                opacity: _textOpacity,
                child: const RepaintBoundary(child: _Plaque()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 36),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeTransition(
                    opacity: _textOpacity,
                    child: RepaintBoundary(
                      child: Column(
                        children: [
                          Text(
                            'TOGETHER WITH THEIR FAMILIES',
                            style: TextStyles.caps.copyWith(fontSize: 11),
                          ),
                          const SizedBox(height: 14),
                          const FittedBox(
                            fit: BoxFit.scaleDown,
                            child: GoldText(
                              '${Wedding.groomShort} & ${Wedding.brideShort}',
                              shine: false,
                              boldness: 1.3,
                              style: TextStyle(
                                fontFamily: Fonts.names,
                                fontSize: 40,
                                height: 1.25,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            Wedding.dateDots,
                            style: TextStyles.caps.copyWith(
                              fontSize: 15,
                              letterSpacing: 5,
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Open the wedding invitation',
                    excludeSemantics: true,
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: _onTapSeal,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([_idle, _seal]),
                          child: const RepaintBoundary(child: _WaxSeal()),
                          builder: (context, child) {
                            final s = _seal.value;
                            final pulse = _idle.value;
                            final scale = s < 0.3
                                ? 1 + s * 0.8 + pulse * 0.04
                                : (1.24 - (s - 0.3) * 1.8).clamp(0.0, 2.0);
                            final opacity = (1 - s).clamp(0.0, 1.0);
                            return Transform.rotate(
                              angle: s * math.pi * 0.6,
                              child: Transform.scale(
                                scale: scale,
                                child: opacity >= 1
                                    ? child
                                    : Opacity(opacity: opacity, child: child),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FadeTransition(
                    opacity: _textOpacity,
                    child: FadeTransition(
                      opacity: _hintPulse,
                      child: RepaintBoundary(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.touch_app_outlined,
                              color: Palette.champagne,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'TAP THE SEAL TO OPEN',
                              style: TextStyles.caps.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Plaque extends StatelessWidget {
  const _Plaque();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xF0250408),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Palette.gold.withValues(alpha: 0.75)),
        boxShadow: const [
          BoxShadow(
            color: Color(0xAA000000),
            blurRadius: 16,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Palette.gold.withValues(alpha: 0.3)),
          ),
        ),
      ),
    );
  }
}

class _DoorPanel extends StatelessWidget {
  const _DoorPanel({required this.left});

  final bool left;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const DamaskBackground(),
        // Inset gold border.
        Padding(
          padding: EdgeInsets.fromLTRB(left ? 18 : 10, 18, left ? 10 : 18, 18),
          child: DecoratedBox(
            decoration: BoxDecoration(
              border: Border.all(
                color: Palette.gold.withValues(alpha: 0.7),
                width: 1.4,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Palette.gold.withValues(alpha: 0.35),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 22,
          left: left ? 22 : null,
          right: left ? null : 22,
          child: GoldCorner(size: 64, quarterTurns: left ? 0 : 1),
        ),
        Positioned(
          bottom: 22,
          left: left ? 22 : null,
          right: left ? null : 22,
          child: GoldCorner(size: 64, quarterTurns: left ? 3 : 2),
        ),
        // Gold seam where the doors meet.
        Align(
          alignment: left ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 3,
            decoration: const BoxDecoration(gradient: Palette.goldFoil),
          ),
        ),
      ],
    );
  }
}

class _WaxSeal extends StatelessWidget {
  const _WaxSeal();

  @override
  Widget build(BuildContext context) {
    // The glow is a soft radial gradient rather than a blurred shadow,
    // which is far cheaper to draw on every frame of the pulse.
    return Container(
      width: 180,
      height: 180,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(0x00E8C77A), Color(0x99E8C77A), Color(0x00E8C77A)],
          stops: [0.6, 0.72, 1],
        ),
      ),
      alignment: Alignment.center,
      child: SizedBox.square(
        dimension: 132,
        child: CustomPaint(
          painter: const _SealPainter(),
          child: Center(
            child: Text(
              Wedding.monogram,
              style: TextStyle(
                fontFamily: Fonts.names,
                fontSize: 34,
                color: Palette.wine,
                shadows: [
                  Shadow(
                    color: Colors.white.withValues(alpha: 0.5),
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SealPainter extends CustomPainter {
  const _SealPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final blob = Path();
    const lobes = 14;
    for (var i = 0; i <= 120; i++) {
      final a = i / 120 * math.pi * 2;
      final rr =
          r * (0.93 + 0.05 * math.sin(a * lobes) + 0.02 * math.sin(a * 5));
      final p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      i == 0 ? blob.moveTo(p.dx, p.dy) : blob.lineTo(p.dx, p.dy);
    }
    blob.close();
    final rect = Offset.zero & size;
    canvas.drawPath(
      blob,
      Paint()
        ..shader = ui.Gradient.radial(
          c - Offset(r * 0.3, r * 0.3),
          r * 1.4,
          const [
            Color(0xFFFFF3CF),
            Palette.gold,
            Palette.goldDeep,
            Color(0xFF7A5216),
          ],
          const [0, 0.35, 0.75, 1],
        ),
    );
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..shader = const LinearGradient(
        begin: Alignment.bottomRight,
        end: Alignment.topLeft,
        colors: [Color(0xFFFFF3CF), Color(0xFF7A5216)],
      ).createShader(rect);
    canvas
      ..drawCircle(c, r * 0.72, ring)
      ..drawCircle(c, r * 0.66, ring..strokeWidth = 0.8);
    // Tiny beads around the ring.
    final bead = Paint()..color = const Color(0xFF8A5E1A);
    for (var i = 0; i < 24; i++) {
      final a = i / 24 * math.pi * 2;
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * (r * 0.8),
        1.6,
        bead,
      );
    }
  }

  @override
  bool shouldRepaint(_SealPainter oldDelegate) => false;
}

class _CurtainPainter extends CustomPainter {
  const _CurtainPainter({required this.left});

  final bool left;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    // Velvet folds: a mirrored gradient repeated across the width.
    final foldWidth = size.width / 6;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(foldWidth, 0),
          const [
            Color(0xFF2A0509),
            Color(0xFF8E1A2C),
            Color(0xFFB02A3E),
            Color(0xFF5A0D18),
          ],
          const [0, 0.45, 0.6, 1],
          TileMode.mirror,
        ),
    );
    // Vertical shading so the curtain looks heavy at the bottom.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          const [Color(0x55000000), Color(0x00000000), Color(0x66000000)],
          const [0, 0.4, 1],
        ),
    );
    // Gold fringe along the bottom hem.
    final fringeTop = size.height - 26;
    canvas.drawRect(
      Rect.fromLTWH(0, fringeTop, size.width, 6),
      Paint()
        ..shader = Palette.goldFoil.createShader(
          Rect.fromLTWH(0, fringeTop, size.width, 6),
        ),
    );
    final tassel = Paint()
      ..color = Palette.gold
      ..strokeWidth = 1.2;
    for (var x = 2.0; x < size.width; x += 5) {
      canvas.drawLine(
        Offset(x, fringeTop + 6),
        Offset(x, size.height - 4),
        tassel,
      );
    }
    // Inner edge highlight where the two curtains meet.
    final edgeX = left ? size.width - 3 : 3.0;
    canvas.drawLine(
      Offset(edgeX, 0),
      Offset(edgeX, size.height),
      Paint()
        ..color = Palette.gold.withValues(alpha: 0.5)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_CurtainPainter oldDelegate) => oldDelegate.left != left;
}

class _ValancePainter extends CustomPainter {
  const _ValancePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(0, 0);
    const swags = 6;
    final sw = size.width / swags;
    path.lineTo(0, size.height * 0.6);
    for (var i = 0; i < swags; i++) {
      path.quadraticBezierTo(
        sw * (i + 0.5),
        size.height * 1.15,
        sw * (i + 1),
        size.height * 0.6,
      );
    }
    path
      ..lineTo(size.width, 0)
      ..close();
    canvas
      ..drawPath(
        path,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, size.height),
            const [Color(0xFF4A0A14), Color(0xFF9C2034)],
          ),
      )
      ..drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..shader = Palette.goldFoil.createShader(Offset.zero & size),
      );
  }

  @override
  bool shouldRepaint(_ValancePainter oldDelegate) => false;
}
