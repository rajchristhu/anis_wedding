import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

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
      child: AnimatedBuilder(
        animation: Listenable.merge([_enter, _ambient]),
        builder: (context, _) {
          final e = Curves.easeOutCubic.transform(_enter.value);
          final title = Curves.easeOut.transform(
            (_enter.value * 2).clamp(0, 1),
          );
          final float = math.sin(_ambient.value * math.pi * 2 * 4) * 6;
          return Column(
            children: [
              Opacity(
                opacity: title,
                child: Transform.translate(
                  offset: Offset(0, -20 * (1 - title)),
                  child: Text(
                    'WELCOME TO OUR WEDDING',
                    style: TextStyles.caps.copyWith(
                      letterSpacing: 4 + 3 * (1 - title),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 34),
              SizedBox(
                width: width + 60,
                height: width * 1.5 + 60,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Rotating light rays, faded out towards the edge.
                    ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const RadialGradient(
                        colors: [Colors.white, Color(0x00FFFFFF)],
                        stops: [0.25, 0.75],
                      ).createShader(bounds),
                      child: Opacity(
                        opacity: e * 0.9,
                        child: Transform.rotate(
                          angle: _ambient.value * math.pi * 2,
                          child: Transform.scale(
                            scale: 1.5,
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: SweepGradient(
                                  colors: [
                                    Color(0x00E8C77A),
                                    Color(0x33E8C77A),
                                    Color(0x00E8C77A),
                                    Color(0x00E8C77A),
                                    Color(0x33E8C77A),
                                    Color(0x00E8C77A),
                                    Color(0x00E8C77A),
                                    Color(0x33E8C77A),
                                    Color(0x00E8C77A),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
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
                      child: Opacity(
                        opacity: e,
                        child: Transform(
                          alignment: Alignment.center,
                          transform: Matrix4.identity()
                            ..setEntry(3, 2, 0.0012)
                            ..rotateX(-_tilt.dy * 0.12 + (1 - e) * 0.9)
                            ..rotateY(_tilt.dx * 0.12)
                            ..translateByDouble(0, float, 0, 1)
                            ..scaleByDouble(0.7 + 0.3 * e, 0.7 + 0.3 * e, 1, 1),
                          child: _FramedArtwork(
                            width: width,
                            glint: _ambient.value,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FramedArtwork extends StatelessWidget {
  const _FramedArtwork({required this.width, required this.glint});

  final double width;
  final double glint;

  @override
  Widget build(BuildContext context) {
    // The glint sweeps once every 6 seconds (4 times per ambient cycle).
    final phase = (glint * 4) % 1.0;
    final x = -2.5 + phase * 8;
    return Container(
      width: width,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: Palette.goldFoil,
        borderRadius: BorderRadius.circular(4),
        boxShadow: [
          BoxShadow(
            color: Palette.gold.withValues(alpha: 0.35),
            blurRadius: 50,
            spreadRadius: 2,
          ),
          const BoxShadow(
            color: Color(0xAA000000),
            blurRadius: 30,
            offset: Offset(0, 20),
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
                  'Save the date illustration of Anish and Mejo dancing, '
                  '24th December 2026',
              child: Image.asset(
                'assets/images/save_the_date.webp',
                width: width,
                fit: BoxFit.cover,
                cacheWidth: 1100,
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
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
                ),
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
