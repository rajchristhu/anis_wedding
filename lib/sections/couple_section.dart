import 'package:material_ui/material_ui.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../data/wedding_details.dart';
import '../theme/palette.dart';
import '../widgets/common.dart';
import '../widgets/gold_text.dart';
import '../widgets/ornaments.dart';
import '../widgets/reveal.dart';

/// Parents' blessing and the couple's names, written in as if by hand.
class CoupleSection extends StatelessWidget {
  /// Creates the section.
  const CoupleSection({super.key});

  @override
  Widget build(BuildContext context) {
    // Read through locals so the parents block can be left out when the
    // invitation names no parents.
    const Family? groomFamily = Wedding.groomFamily;
    const Family? brideFamily = Wedding.brideFamily;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
      child: Column(
        children: [
          Reveal(
            style: RevealStyle.zoom,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  GoldText(
                    Wedding.groomShort.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: Fonts.caps,
                      fontSize: 44,
                      letterSpacing: 6,
                      height: 1,
                    ),
                  ),
                  const Text(
                    '&',
                    style: TextStyle(
                      fontFamily: Fonts.script,
                      fontSize: 40,
                      color: Palette.rose,
                      height: 1,
                    ),
                  ),
                  GoldText(
                    Wedding.brideShort.toUpperCase(),
                    style: const TextStyle(
                      fontFamily: Fonts.caps,
                      fontSize: 44,
                      letterSpacing: 6,
                      height: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Reveal(child: GoldFlourish(width: 280)),
          const SizedBox(height: 40),
          const SectionHeader(title: 'Wedding Invitation'),
          const SizedBox(height: 24),
          if (groomFamily != null && brideFamily != null) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Reveal(
                    style: RevealStyle.fromLeft,
                    child: _FamilyBlock(
                      family: groomFamily,
                      role: "Groom's parents",
                    ),
                  ),
                ),
                const _HeartDivider(),
                Expanded(
                  child: Reveal(
                    style: RevealStyle.fromRight,
                    child: _FamilyBlock(
                      family: brideFamily,
                      role: "Bride's parents",
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ] else
            const SizedBox(height: 6),
          Reveal(
            child: Text(
              Wedding.inviteLine,
              textAlign: TextAlign.center,
              style: TextStyles.body.copyWith(
                fontSize: 19,
                fontStyle: FontStyle.italic,
                color: Palette.champagne,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 26),
          const _PersonLabel(Wedding.groomTitle),
          const _HandwrittenName(text: Wedding.groomFull),
          const _PersonLabel(Wedding.groomDegree),
          const SizedBox(height: 4),
          const Reveal(
            style: RevealStyle.zoom,
            child: Text(
              '&',
              style: TextStyle(
                fontFamily: Fonts.names,
                fontSize: 40,
                color: Palette.rose,
                shadows: [
                  Shadow(color: Palette.rose, offset: Offset(0.7, 0)),
                  Shadow(color: Palette.rose, offset: Offset(-0.7, 0)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          const _PersonLabel(Wedding.brideTitle),
          const _HandwrittenName(
            text: Wedding.brideFull,
            delay: Duration(milliseconds: 300),
          ),
          const _PersonLabel(Wedding.brideDegree),
        ],
      ),
    );
  }
}

class _FamilyBlock extends StatelessWidget {
  const _FamilyBlock({required this.family, required this.role});

  final Family family;
  final String role;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          role.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyles.caps.copyWith(fontSize: 10, color: Palette.gold),
        ),
        const SizedBox(height: 10),
        ..._person(family.father, family.fatherNote),
        const SizedBox(height: 8),
        ..._person(family.mother, family.motherNote),
      ],
    );
  }

  List<Widget> _person(String name, String note) => [
    Text(
      name,
      textAlign: TextAlign.center,
      style: TextStyles.body.copyWith(
        fontSize: 19,
        fontWeight: FontWeight.w600,
      ),
    ),
    if (note.isNotEmpty)
      Text(
        note,
        textAlign: TextAlign.center,
        style: TextStyles.body.copyWith(
          fontSize: 14,
          color: Palette.champagne.withValues(alpha: 0.8),
          fontStyle: FontStyle.italic,
        ),
      ),
  ];
}

/// Small caps line around a name: the honorific above, the degree below.
class _PersonLabel extends StatelessWidget {
  const _PersonLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) {
      return const SizedBox.shrink();
    }
    return Reveal(
      child: Text(
        text.toUpperCase(),
        textAlign: TextAlign.center,
        style: TextStyles.caps.copyWith(fontSize: 12, color: Palette.gold),
      ),
    );
  }
}

class _HeartDivider extends StatelessWidget {
  const _HeartDivider();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          Container(
            width: 1,
            height: 50,
            color: Palette.gold.withValues(alpha: 0.7),
          ),
          const Icon(Icons.favorite, color: Palette.rose, size: 18),
          Container(
            width: 1,
            height: 50,
            color: Palette.gold.withValues(alpha: 0.7),
          ),
        ],
      ),
    );
  }
}

/// A script name that appears left-to-right, like ink from a pen.
class _HandwrittenName extends StatefulWidget {
  const _HandwrittenName({required this.text, this.delay = Duration.zero});

  final String text;
  final Duration delay;

  @override
  State<_HandwrittenName> createState() => _HandwrittenNameState();
}

class _HandwrittenNameState extends State<_HandwrittenName>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  final Key _key = UniqueKey();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: _key,
      onVisibilityChanged: (info) {
        if (info.visibleFraction > 0.5 && _controller.isDismissed && mounted) {
          if (MediaQuery.disableAnimationsOf(context)) {
            _controller.value = 1;
          } else {
            Future<void>.delayed(widget.delay, () {
              if (mounted) {
                _controller.forward();
              }
            });
          }
        }
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = Curves.easeInOutSine.transform(_controller.value);
          return ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => LinearGradient(
              colors: const [Colors.white, Colors.white, Color(0x00FFFFFF)],
              stops: [0, t, (t + 0.08).clamp(0, 1)],
            ).createShader(bounds),
            child: child,
          );
        },
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: GoldText(
            widget.text,
            boldness: 1.4,
            style: const TextStyle(
              fontFamily: Fonts.names,
              fontSize: 46,
              height: 1.35,
            ),
          ),
        ),
      ),
    );
  }
}
