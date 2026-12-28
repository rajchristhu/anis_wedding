import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/wedding_details.dart';
import '../services/links.dart';
import '../theme/palette.dart';
import '../widgets/common.dart';
import '../widgets/developer_watermark.dart';
import '../widgets/gold_text.dart';
import '../widgets/ornaments.dart';
import '../widgets/reveal.dart';

/// Closing blessing, share button and signature.
class FooterSection extends StatelessWidget {
  /// Creates the footer.
  const FooterSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 90),
      child: Column(
        children: [
          const Reveal(child: GoldFlourish(width: 300)),
          const SizedBox(height: 26),
          Reveal(
            child: Text(
              Wedding.presenceLine,
              textAlign: TextAlign.center,
              style: TextStyles.body.copyWith(
                fontSize: 24,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 26),
          Reveal(
            child: Text(
              'WITH LOVE',
              style: TextStyles.caps.copyWith(fontSize: 12),
            ),
          ),
          const SizedBox(height: 6),
          const Reveal(
            style: RevealStyle.zoom,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: GoldText(
                '${Wedding.groomShort} & ${Wedding.brideShort}',
                boldness: 1.5,
                style: TextStyle(
                  fontFamily: Fonts.names,
                  fontSize: 52,
                  height: 1.35,
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          if (Wedding.compliments.isNotEmpty)
            const Reveal(child: _Compliments()),
          const SizedBox(height: 26),
          Reveal(
            child: GoldButton(
              label: 'Share the invitation',
              icon: Icons.share,
              outlined: true,
              onPressed: () => unawaited(
                Links.open(
                  Links.whatsApp(
                    'You are invited to the wedding of ${Wedding.groomFull} & '
                    '${Wedding.brideFull} on ${Wedding.wedding.dateLine} at '
                    '${Wedding.wedding.venue}, ${Wedding.wedding.address}. '
                    '${Uri.base.removeFragment()}',
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 40),
          Text(
            Wedding.hashtag,
            style: TextStyles.caps.copyWith(color: Palette.gold, fontSize: 12),
          ),
          const SizedBox(height: 48),
          // Developer credit at the very end of the page.
          const DeveloperWatermark(),
        ],
      ),
    );
  }
}

/// "With best compliments from" block from the printed card.
class _Compliments extends StatelessWidget {
  const _Compliments();

  @override
  Widget build(BuildContext context) {
    final names = TextStyles.body.copyWith(
      fontSize: 19,
      fontStyle: FontStyle.italic,
      color: Palette.ivory,
    );
    return Column(
      children: [
        Text(
          'WITH BEST COMPLIMENTS FROM',
          textAlign: TextAlign.center,
          style: TextStyles.caps.copyWith(fontSize: 11),
        ),
        const SizedBox(height: 6),
        for (final (i, name) in Wedding.compliments.indexed)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(name, style: names),
              // The family dog signs with his paws.
              if (i == Wedding.compliments.length - 1 && name == 'Milo') ...[
                const SizedBox(width: 6),
                const Icon(Icons.pets, size: 16, color: Palette.gold),
              ],
            ],
          ),
      ],
    );
  }
}
