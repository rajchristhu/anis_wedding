import 'package:material_ui/material_ui.dart';

import '../data/wedding_details.dart';
import '../theme/palette.dart';
import '../widgets/reveal.dart';

/// The wedding month with a beating heart on the wedding day and a ring on
/// the betrothal day.
class CalendarSection extends StatefulWidget {
  /// Creates the calendar.
  const CalendarSection({super.key});

  @override
  State<CalendarSection> createState() => _CalendarSectionState();
}

class _CalendarSectionState extends State<CalendarSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _beat.stop();
    } else if (!_beat.isAnimating) {
      _beat.repeat();
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final year = Wedding.wedding.localDate.year;
    final month = Wedding.wedding.localDate.month;
    final first = DateTime(year, month);
    final leading = first.weekday - 1; // Monday-first grid.
    final days = DateTime(year, month + 1, 0).day;
    final weddingDay = Wedding.wedding.localDate.day;
    final betrothalDay = Wedding.betrothal.localDate.day;
    const labels = ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
      child: Reveal(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            children: [
              Text(
                '${Wedding.months[month - 1]} $year',
                style: TextStyles.body.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (final l in labels)
                    Expanded(
                      child: Center(
                        child: Text(
                          l,
                          style: TextStyles.caps.copyWith(
                            fontSize: 10,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Container(
                height: 1,
                color: Palette.gold,
                margin: const EdgeInsets.symmetric(vertical: 8),
              ),
              GridView.count(
                crossAxisCount: 7,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < leading; i++) const SizedBox.shrink(),
                  for (var d = 1; d <= days; d++)
                    Center(
                      child: d == weddingDay
                          ? AnimatedBuilder(
                              animation: _beat,
                              builder: (context, child) {
                                final t = _beat.value;
                                // Double "lub-dub" heartbeat.
                                final s =
                                    1 +
                                    0.18 *
                                        Curves.easeOut.transform(
                                          (1 - (t * 4 - 0).abs()).clamp(0, 1),
                                        ) +
                                    0.12 *
                                        Curves.easeOut.transform(
                                          (1 - (t * 4 - 1.3).abs()).clamp(0, 1),
                                        );
                                return Transform.scale(scale: s, child: child);
                              },
                              child: Semantics(
                                label:
                                    '${Wedding.months[month - 1]} $d, '
                                    'wedding day',
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    const Icon(
                                      Icons.favorite,
                                      color: Palette.rose,
                                      size: 40,
                                    ),
                                    Text(
                                      '$d',
                                      style: TextStyles.caps.copyWith(
                                        fontSize: 12,
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Container(
                              width: 34,
                              height: 34,
                              alignment: Alignment.center,
                              decoration: d == betrothalDay
                                  ? BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Palette.gold,
                                        width: 1.4,
                                      ),
                                    )
                                  : null,
                              child: Text(
                                '$d',
                                style: TextStyles.body.copyWith(fontSize: 16),
                              ),
                            ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 18,
                runSpacing: 6,
                children: [
                  _legend(
                    const Icon(
                      Icons.circle_outlined,
                      color: Palette.gold,
                      size: 14,
                    ),
                    '$betrothalDay · ${Wedding.betrothal.title}',
                  ),
                  _legend(
                    const Icon(Icons.favorite, color: Palette.rose, size: 14),
                    '$weddingDay · ${Wedding.wedding.title}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _legend(Widget icon, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      icon,
      const SizedBox(width: 6),
      Text(text, style: TextStyles.body.copyWith(fontSize: 15)),
    ],
  );
}
