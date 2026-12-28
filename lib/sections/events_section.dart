import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/wedding_details.dart';
import '../services/links.dart';
import '../theme/palette.dart';
import '../widgets/common.dart';
import '../widgets/reveal.dart';

/// The two celebrations as an animated timeline of cards.
class EventsSection extends StatelessWidget {
  /// Creates the section.
  const EventsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 18),
      child: Column(
        children: [
          const SectionHeader(title: 'Wedding Celebration'),
          const SizedBox(height: 30),
          for (final (i, event) in Wedding.events.indexed) ...[
            if (i > 0) const _TimelineJoin(),
            Reveal(
              style: i.isEven ? RevealStyle.fromLeft : RevealStyle.fromRight,
              child: _EventCard(event: event, step: i + 1),
            ),
          ],
        ],
      ),
    );
  }
}

class _TimelineJoin extends StatelessWidget {
  const _TimelineJoin();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Container(
            width: 1.5,
            height: 30,
            color: Palette.gold.withValues(alpha: 0.6),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Palette.gold),
              color: Palette.maroon,
            ),
            child: const Icon(Icons.favorite, color: Palette.rose, size: 16),
          ),
          Container(
            width: 1.5,
            height: 30,
            color: Palette.gold.withValues(alpha: 0.6),
          ),
        ],
      ),
    );
  }
}

class _EventCard extends StatefulWidget {
  const _EventCard({required this.event, required this.step});

  final WeddingEvent event;
  final int step;

  @override
  State<_EventCard> createState() => _EventCardState();
}

class _EventCardState extends State<_EventCard> {
  Offset _tilt = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final isWedding = event.kind == EventKind.wedding;
    return MouseRegion(
      onHover: (e) {
        final box = context.findRenderObject() as RenderBox?;
        if (box == null) {
          return;
        }
        setState(() {
          _tilt = Offset(
            e.localPosition.dx / box.size.width - 0.5,
            e.localPosition.dy / box.size.height - 0.5,
          );
        });
      },
      onExit: (_) => setState(() => _tilt = Offset.zero),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: _tilt),
        duration: const Duration(milliseconds: 250),
        builder: (context, tilt, child) => Transform(
          alignment: Alignment.center,
          // A gentle 2D lift while hovered.
          transform: Matrix4.identity()
            ..translateByDouble(tilt.dx * 6, tilt == Offset.zero ? 0 : -6, 0, 1)
            ..scaleByDouble(
              tilt == Offset.zero ? 1 : 1.015,
              tilt == Offset.zero ? 1 : 1.015,
              1,
              1,
            ),
          child: child,
        ),
        child: OrnateCard(
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: Palette.goldFoil,
                  boxShadow: [
                    BoxShadow(
                      color: Palette.gold.withValues(alpha: 0.4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Icon(
                  isWedding ? Icons.church : Icons.nightlife,
                  color: Palette.maroon,
                  size: 30,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'PART ${widget.step}',
                style: TextStyles.caps.copyWith(
                  fontSize: 10,
                  color: Palette.gold,
                ),
              ),
              Text(
                event.title,
                textAlign: TextAlign.center,
                style: TextStyles.script.copyWith(
                  fontSize: 40,
                  color: Palette.ivory,
                ),
              ),
              Text(
                event.subtitle,
                textAlign: TextAlign.center,
                style: TextStyles.body.copyWith(
                  fontStyle: FontStyle.italic,
                  color: Palette.champagne,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                event.hasTime
                    ? '${event.timeLabel}   ·   ${event.weekday.toUpperCase()}'
                    : event.weekday.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyles.caps.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 10),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: DateBadge(date: event.localDate),
              ),
              const SizedBox(height: 18),
              Text(
                event.venue.toUpperCase(),
                textAlign: TextAlign.center,
                style: TextStyles.caps.copyWith(
                  fontSize: 16,
                  color: Palette.gold,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                event.address,
                textAlign: TextAlign.center,
                style: TextStyles.body.copyWith(fontSize: 17),
              ),
              if (event.followedBy.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'FOLLOWED BY',
                  style: TextStyles.caps.copyWith(fontSize: 10),
                ),
                const SizedBox(height: 4),
                Text(
                  event.followedBy.toUpperCase(),
                  textAlign: TextAlign.center,
                  style: TextStyles.caps.copyWith(
                    fontSize: 14,
                    color: Palette.gold,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 10,
                runSpacing: 10,
                children: [
                  GoldButton(
                    label: 'Get directions',
                    icon: Icons.near_me,
                    onPressed: () =>
                        unawaited(Links.open(Links.directions(event))),
                  ),
                  GoldButton(
                    label: 'Add to calendar',
                    icon: Icons.event_available,
                    outlined: true,
                    onPressed: () =>
                        unawaited(Links.open(Links.calendar(event))),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
