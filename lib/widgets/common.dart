import 'package:material_ui/material_ui.dart';

import '../theme/palette.dart';
import 'gold_text.dart';
import 'ornaments.dart';
import 'reveal.dart';

/// A section heading: small caps kicker, script title and a flourish.
class SectionHeader extends StatelessWidget {
  /// Creates a heading.
  const SectionHeader({required this.title, this.kicker, super.key});

  /// Script title.
  final String title;

  /// Optional small capitals line above the title.
  final String? kicker;

  @override
  Widget build(BuildContext context) {
    final kicker = this.kicker;
    return Reveal(
      child: Column(
        children: [
          if (kicker != null) ...[
            Text(kicker.toUpperCase(), style: TextStyles.caps),
            const SizedBox(height: 6),
          ],
          Semantics(
            header: true,
            child: GoldText(
              title,
              style: TextStyles.script.copyWith(fontSize: 46),
            ),
          ),
          const SizedBox(height: 8),
          const GoldFlourish(width: 220),
        ],
      ),
    );
  }
}

/// A pill-shaped gold button with a soft glow.
class GoldButton extends StatefulWidget {
  /// Creates a button.
  const GoldButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.outlined = false,
    super.key,
  });

  /// Button text.
  final String label;

  /// Tap handler; null disables the button.
  final VoidCallback? onPressed;

  /// Optional leading icon.
  final IconData? icon;

  /// Whether to draw only a gold outline.
  final bool outlined;

  @override
  State<GoldButton> createState() => _GoldButtonState();
}

class _GoldButtonState extends State<GoldButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onPressed != null;
    final fg = widget.outlined ? Palette.gold : Palette.maroon;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      excludeSemantics: true,
      child: MouseRegion(
        cursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onPressed,
          child: AnimatedScale(
            scale: _hover && enabled ? 1.05 : 1,
            duration: const Duration(milliseconds: 200),
            child: AnimatedOpacity(
              opacity: enabled ? 1 : 0.5,
              duration: const Duration(milliseconds: 200),
              child: Container(
                constraints: const BoxConstraints(minHeight: 46),
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: widget.outlined ? null : Palette.goldFoil,
                  borderRadius: BorderRadius.circular(40),
                  border: Border.all(color: Palette.gold, width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Palette.gold.withValues(
                        alpha: _hover ? 0.45 : 0.18,
                      ),
                      blurRadius: _hover ? 22 : 12,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null) ...[
                      Icon(widget.icon, size: 18, color: fg),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(
                        widget.label.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: TextStyles.caps.copyWith(
                          color: fg,
                          fontSize: 12,
                          letterSpacing: 2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A translucent maroon card with a fine gold border and corner ornaments.
class OrnateCard extends StatelessWidget {
  /// Creates a card.
  const OrnateCard({
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(24, 32, 24, 32),
    super.key,
  });

  /// Card content.
  final Widget child;

  /// Inner padding.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Palette.wine.withValues(alpha: 0.55),
                Palette.night.withValues(alpha: 0.6),
              ],
            ),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Palette.gold.withValues(alpha: 0.55)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x66000000),
                blurRadius: 30,
                offset: Offset(0, 14),
              ),
            ],
          ),
          child: child,
        ),
        const Positioned(left: 4, top: 4, child: GoldCorner(size: 44)),
        const Positioned(
          right: 4,
          top: 4,
          child: GoldCorner(size: 44, quarterTurns: 1),
        ),
        const Positioned(
          right: 4,
          bottom: 4,
          child: GoldCorner(size: 44, quarterTurns: 2),
        ),
        const Positioned(
          left: 4,
          bottom: 4,
          child: GoldCorner(size: 44, quarterTurns: 3),
        ),
      ],
    );
  }
}

/// The ornate date badge from the original invitation: "24 | DECEMBER 2026".
class DateBadge extends StatelessWidget {
  /// Creates a badge for [date].
  const DateBadge({required this.date, super.key});

  /// Day to show.
  final DateTime date;

  static const _months = [
    'JANUARY',
    'FEBRUARY',
    'MARCH',
    'APRIL',
    'MAY',
    'JUNE',
    'JULY',
    'AUGUST',
    'SEPTEMBER',
    'OCTOBER',
    'NOVEMBER',
    'DECEMBER',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.filter_vintage, color: Palette.gold, size: 22),
        const SizedBox(width: 10),
        GoldText(
          '${date.day}',
          shine: false,
          style: const TextStyle(
            fontFamily: Fonts.serif,
            fontSize: 54,
            height: 1,
          ),
        ),
        Container(
          width: 1.2,
          height: 46,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          color: Palette.gold,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _months[date.month - 1],
              style: TextStyles.caps.copyWith(fontSize: 14),
            ),
            Text('${date.year}', style: TextStyles.caps.copyWith(fontSize: 14)),
          ],
        ),
        const SizedBox(width: 10),
        const Icon(Icons.filter_vintage, color: Palette.gold, size: 22),
      ],
    );
  }
}
