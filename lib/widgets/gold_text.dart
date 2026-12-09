import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';

/// Text painted with a metallic gold gradient and a slow travelling shine.
class GoldText extends StatefulWidget {
  /// Creates gold text.
  const GoldText(
    this.text, {
    this.style = TextStyles.script,
    this.textAlign = TextAlign.center,
    this.shine = true,
    super.key,
  });

  /// The words to show.
  final String text;

  /// Base style; its colour is replaced by the gold foil.
  final TextStyle style;

  /// Alignment of the text.
  final TextAlign textAlign;

  /// Whether a light sweep travels across the letters.
  final bool shine;

  @override
  State<GoldText> createState() => _GoldTextState();
}

class _GoldTextState extends State<GoldText>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate = widget.shine && !MediaQuery.disableAnimationsOf(context);
    if (animate && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!animate) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Text(
      widget.text,
      textAlign: widget.textAlign,
      style: widget.style.copyWith(color: Colors.white),
    );
    final base = ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: Palette.goldFoil.createShader,
      child: text,
    );
    if (!widget.shine) {
      return base;
    }
    return Stack(
      children: [
        base,
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                // The shine crosses the text in the first 40% of each cycle.
                final p = (_controller.value / 0.4).clamp(0.0, 1.0);
                final x = -2.0 + 4.0 * p;
                return ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => LinearGradient(
                    begin: Alignment(x - 0.5, -0.3),
                    end: Alignment(x + 0.5, 0.3),
                    colors: const [
                      Color(0x00FFFFFF),
                      Color(0xCCFFFBEF),
                      Color(0x00FFFFFF),
                    ],
                  ).createShader(bounds),
                  child: text,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
