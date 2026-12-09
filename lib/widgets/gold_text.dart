import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// Text painted with a metallic gold gradient and an occasional travelling
/// shine.
///
/// The gradient is applied as the text's own paint shader instead of a
/// ShaderMask, so no off-screen layer is needed: cheap even on low-end
/// phones.
class GoldText extends StatefulWidget {
  /// Creates gold text.
  const GoldText(
    this.text, {
    this.style = TextStyles.script,
    this.textAlign = TextAlign.center,
    this.shine = true,
    this.boldness = 0,
    super.key,
  });

  /// The words to show.
  final String text;

  /// Base style; its colour is replaced by the gold foil.
  final TextStyle style;

  /// Alignment of the text.
  final TextAlign textAlign;

  /// Whether a light sweep travels across the letters now and then.
  final bool shine;

  /// Width of a matching gold outline drawn under the letters, in logical
  /// pixels. Thickens fonts that ship only a regular weight; 0 draws none.
  final double boldness;

  @override
  State<GoldText> createState() => _GoldTextState();
}

class _GoldTextState extends State<GoldText>
    with SingleTickerProviderStateMixin {
  // A 1.6 s sweep every 7 s. Between sweeps no ticker runs at all, so the
  // text costs nothing.
  late final AnimationController _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  Timer? _timer;
  late Widget _static = _text(-1);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = widget.shine && !MediaQuery.disableAnimationsOf(context);
    if (animate && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 7), (_) {
        if (mounted) {
          unawaited(_sweep.forward(from: 0).orCancel.catchError((Object _) {}));
        }
      });
    } else if (!animate) {
      _timer?.cancel();
      _timer = null;
      _sweep.stop();
    }
  }

  @override
  void didUpdateWidget(GoldText oldWidget) {
    super.didUpdateWidget(oldWidget);
    _static = _text(-1);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sweep.dispose();
    super.dispose();
  }

  /// Approximate box the text occupies, used to size the gradient.
  Rect get _bounds {
    final size = widget.style.fontSize ?? 14;
    return Rect.fromLTWH(0, 0, size * 0.55 * widget.text.length, size * 1.3);
  }

  Shader _shader(double sweep) {
    if (sweep < -0.5) {
      return Palette.goldFoil.createShader(_bounds);
    }
    // Foil colours with a bright band at position [sweep].
    final a = (sweep - 0.12).clamp(0.0, 1.0);
    final b = sweep.clamp(0.0, 1.0);
    final c = (sweep + 0.12).clamp(0.0, 1.0);
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: const [
        Palette.goldDeep,
        Palette.gold,
        Color(0xFFFFFBEF),
        Palette.gold,
        Palette.goldDeep,
      ],
      stops: [0, a, b, c, 1],
    ).createShader(_bounds);
  }

  Widget _text(double sweep) {
    final shader = _shader(sweep);
    final fill = Text(
      widget.text,
      textAlign: widget.textAlign,
      style: widget.style.copyWith(foreground: Paint()..shader = shader),
    );
    if (widget.boldness <= 0) {
      return fill;
    }
    return Stack(
      alignment: Alignment.center,
      children: [
        Text(
          widget.text,
          textAlign: widget.textAlign,
          style: widget.style.copyWith(
            foreground: Paint()
              ..shader = shader
              ..style = PaintingStyle.stroke
              ..strokeWidth = widget.boldness
              ..strokeJoin = StrokeJoin.round,
          ),
        ),
        fill,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.shine) {
      return _static;
    }
    return AnimatedBuilder(
      animation: _sweep,
      builder: (context, _) {
        if (!_sweep.isAnimating) {
          return _static;
        }
        return _text(-0.2 + 1.4 * _sweep.value);
      },
    );
  }
}
