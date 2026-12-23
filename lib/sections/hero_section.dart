import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wedding_details.dart';
import '../theme/palette.dart';
import '../widgets/ornaments.dart';

/// The save-the-date artwork in a glowing gold frame, with rotating light
/// rays behind it. Plays its entrance once [opened] turns true.
class HeroSection extends StatefulWidget {
  /// Creates the hero.
  const HeroSection({required this.opened, super.key});

  /// Becomes true when the intro curtains have parted.
  final ValueListenable<bool> opened;

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with TickerProviderStateMixin {
  late final AnimationController _enter = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );
  late final AnimationController _ambient = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );
  late final Animation<double> _titleIn = CurvedAnimation(
    parent: _enter,
    curve: const Interval(0, 0.5, curve: Curves.easeOut),
  );
  late final Animation<Offset> _titleSlide = Tween<Offset>(
    begin: const Offset(0, -1),
    end: Offset.zero,
  ).animate(_titleIn);
  late final Animation<double> _raysIn = CurvedAnimation(
    parent: _enter,
    curve: Curves.easeOutCubic,
  ).drive(Tween<double>(begin: 0, end: 0.9));
  Offset _tilt = Offset.zero;

  @override
  void initState() {
    super.initState();
    widget.opened.addListener(_maybeEnter);
    _maybeEnter();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ambient.stop();
    } else if (!_ambient.isAnimating) {
      _ambient.repeat();
    }
  }

  void _maybeEnter() {
    if (widget.opened.value && _enter.isDismissed) {
      _enter.forward();
    }
  }

  @override
  void dispose() {
    widget.opened.removeListener(_maybeEnter);
    _enter.dispose();
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = math.min(MediaQuery.sizeOf(context).width - 48, 440.0);
    return Padding(
      padding: const EdgeInsets.only(top: 70, bottom: 30),
      child: Column(
        children: [
          FadeTransition(
            opacity: _titleIn,
            child: SlideTransition(
              position: _titleSlide,
              child: Text(
                'WELCOME TO OUR WEDDING',
                style: TextStyles.caps.copyWith(letterSpacing: 4),
              ),
            ),
          ),
          const SizedBox(height: 34),
          SizedBox(
            width: width + 60,
            height: width * 1.25 + 60,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Rotating light rays: painted once, then only the layer turns.
                FadeTransition(
                  opacity: _raysIn,
                  child: RotationTransition(
                    turns: _ambient,
                    child: const RepaintBoundary(child: _Rays()),
                  ),
                ),
                MouseRegion(
                  onHover: (event) {
                    final box = context.findRenderObject() as RenderBox?;
                    if (box == null) {
                      return;
                    }
                    final local = box.globalToLocal(event.position);
                    setState(() {
                      _tilt = Offset(
                        (local.dx / box.size.width - 0.5) * 2,
                        (local.dy / box.size.height - 0.5) * 2,
                      );
                    });
                  },
                  onExit: (_) => setState(() => _tilt = Offset.zero),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_enter, _ambient]),
                    child: Stack(
                      children: [
                        RepaintBoundary(child: _FramedArtwork(width: width)),
                        Positioned.fill(
                          left: 13,
                          top: 13,
                          right: 13,
                          bottom: 13,
                          child: _Glint(ambient: _ambient),
                        ),
                      ],
                    ),
                    builder: (context, child) {
                      final e = Curves.easeOutCubic.transform(_enter.value);
                      final float =
                          math.sin(_ambient.value * math.pi * 2 * 4) * 6;
                      final framed = Transform(
                        alignment: Alignment.center,
                        // 2D only: rises and grows into place, then
                        // floats; drifts gently towards the mouse.
                        transform: Matrix4.identity()
                          ..translateByDouble(
                            _tilt.dx * 8,
                            float + 60 * (1 - e) + _tilt.dy * 8,
                            0,
                            1,
                          )
                          ..rotateZ(_tilt.dx * 0.015)
                          ..scaleByDouble(0.7 + 0.3 * e, 0.7 + 0.3 * e, 1, 1),
                        child: child,
                      );
                      // Never fully transparent, so the artwork is uploaded to
                      // the GPU before the curtains open rather than during.
                      return e >= 1
                          ? framed
                          : Opacity(opacity: math.max(e, 0.01), child: framed);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Rays extends StatelessWidget {
  const _Rays();

  @override
  Widget build(BuildContext context) {
    return const CustomPaint(size: Size.infinite, painter: _RaysPainter());
  }
}

/// Soft gold light rays fading out from the centre, drawn as wedges with a
/// radial gradient: no masking layer needed.
class _RaysPainter extends CustomPainter {
  const _RaysPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.longestSide * 0.62;
    final paint = Paint()
      ..shader = ui.Gradient.radial(
        c,
        r,
        const [Color(0x40E8C77A), Color(0x14E8C77A), Color(0x00E8C77A)],
        const [0, 0.5, 1],
      );
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6;
      final w = i.isEven ? 0.13 : 0.05;
      final path = Path()
        ..moveTo(c.dx, c.dy)
        ..lineTo(c.dx + math.cos(a - w) * r, c.dy + math.sin(a - w) * r)
        ..lineTo(c.dx + math.cos(a + w) * r, c.dy + math.sin(a + w) * r)
        ..close();
      canvas.drawPath(path, paint);
    }
    canvas.drawCircle(
      c,
      r * 0.55,
      Paint()
        ..shader = ui.Gradient.radial(c, r * 0.55, const [
          Color(0x2EE8C77A),
          Color(0x00E8C77A),
        ]),
    );
  }

  @override
  bool shouldRepaint(_RaysPainter oldDelegate) => false;
}

/// A diagonal light sweep over the artwork, every 6 seconds.
class _Glint extends StatelessWidget {
  const _Glint({required this.ambient});

  final Animation<double> ambient;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: ambient,
          builder: (context, _) {
            final phase = (ambient.value * 4) % 1.0;
            // Only paint while the sweep is actually over the image.
            if (phase > 0.55) {
              return const SizedBox.shrink();
            }
            final x = -2.5 + phase * 8;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment(x - 0.6, -1),
                  end: Alignment(x + 0.6, 1),
                  colors: const [
                    Color(0x00FFFFFF),
                    Color(0x55FFFFFF),
                    Color(0x00FFFFFF),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _FramedArtwork extends StatelessWidget {
  const _FramedArtwork({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: Palette.goldFoil,
        borderRadius: BorderRadius.circular(4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 18,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(3),
        color: Palette.night,
        child: Stack(
          children: [
            Semantics(
              image: true,
              label:
                  'Save the date card of ${Wedding.groomShort} and '
                  '${Wedding.brideShort}, ${Wedding.wedding.dateLong}',
              child: Image.asset(
                'assets/images/save_the_date.webp',
                width: width,
                fit: BoxFit.cover,
                cacheWidth: 1100,
              ),
            ),
            const Positioned(left: 2, top: 2, child: GoldCorner(size: 54)),
            const Positioned(
              right: 2,
              top: 2,
              child: GoldCorner(size: 54, quarterTurns: 1),
            ),
            const Positioned(
              right: 2,
              bottom: 2,
              child: GoldCorner(size: 54, quarterTurns: 2),
            ),
            const Positioned(
              left: 2,
              bottom: 2,
              child: GoldCorner(size: 54, quarterTurns: 3),
            ),
          ],
        ),
      ),
    );
  }
}
