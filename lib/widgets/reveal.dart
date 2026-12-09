import 'package:material_ui/material_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

/// How a [Reveal] child enters the screen.
enum RevealStyle {
  /// Rises up while fading in.
  rise,

  /// Grows from slightly smaller while fading in.
  zoom,

  /// Slides in from the left.
  fromLeft,

  /// Slides in from the right.
  fromRight,
}

/// Animates its child into view the first time it scrolls on screen.
class Reveal extends StatefulWidget {
  /// Creates a reveal-on-scroll wrapper.
  const Reveal({
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 900),
    this.style = RevealStyle.rise,
    super.key,
  });

  /// The widget to reveal.
  final Widget child;

  /// Wait before starting, to stagger siblings.
  final Duration delay;

  /// Length of the entrance.
  final Duration duration;

  /// Entrance motion.
  final RevealStyle style;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );
  final Key _detectorKey = UniqueKey();
  bool _started = false;

  void _onVisibility(VisibilityInfo info) {
    if (_started || info.visibleFraction < 0.12 || !mounted) {
      return;
    }
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      return;
    }
    Future<void>.delayed(widget.delay, () {
      if (mounted) {
        _controller.forward();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _detectorKey,
      onVisibilityChanged: _onVisibility,
      child: AnimatedBuilder(
        animation: _curve,
        child: RepaintBoundary(child: widget.child),
        builder: (context, child) {
          final t = _curve.value;
          if (t >= 1) {
            return child!;
          }
          final inv = 1 - t;
          final Matrix4 transform = switch (widget.style) {
            RevealStyle.rise => Matrix4.translationValues(0, 48 * inv, 0),
            RevealStyle.zoom => Matrix4.diagonal3Values(
              0.85 + 0.15 * t,
              0.85 + 0.15 * t,
              1,
            ),
            RevealStyle.fromLeft => Matrix4.translationValues(-60 * inv, 0, 0),
            RevealStyle.fromRight => Matrix4.translationValues(60 * inv, 0, 0),
          };
          return Opacity(
            opacity: t,
            child: Transform(
              alignment: Alignment.center,
              transform: transform,
              child: child,
            ),
          );
        },
      ),
    );
  }
}
