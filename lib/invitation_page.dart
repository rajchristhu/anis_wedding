import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'sections/calendar_section.dart';
import 'sections/countdown_section.dart';
import 'sections/couple_section.dart';
import 'sections/envelope_intro.dart';
import 'sections/events_section.dart';
import 'sections/footer_section.dart';
import 'sections/guestbook_section.dart';
import 'sections/hero_section.dart';
import 'sections/scratch_section.dart';
import 'services/music.dart';
import 'theme/palette.dart';
import 'widgets/developer_watermark.dart';
import 'widgets/music_button.dart';
import 'widgets/ornaments.dart';
import 'widgets/petal_rain.dart';

/// The whole invitation: intro overlay on top of a single scrolling page.
class InvitationPage extends StatefulWidget {
  /// Creates the page.
  const InvitationPage({super.key});

  @override
  State<InvitationPage> createState() => _InvitationPageState();
}

class _InvitationPageState extends State<InvitationPage> {
  final _music = Music();
  final _scroll = ScrollController();
  final _opened = ValueNotifier<bool>(false);
  bool _introGone = false;

  @override
  void dispose() {
    _music.dispose();
    _scroll.dispose();
    _opened.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: Palette.night,
      body: Stack(
        children: [
          const Positioned.fill(child: DamaskBackground()),
          Positioned.fill(
            child: Scrollbar(
              controller: _scroll,
              child: SingleChildScrollView(
                controller: _scroll,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 580),
                    child: Column(
                      children: [
                        HeroSection(opened: _opened),
                        const CoupleSection(),
                        const ScratchSection(),
                        const CountdownSection(),
                        const EventsSection(),
                        const CalendarSection(),
                        const GuestbookSection(),
                        const FooterSection(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const Positioned.fill(child: PetalRain()),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _ScrollProgress(controller: _scroll),
          ),
          if (_introGone)
            Positioned(
              right: 18,
              bottom: 18 + padding.bottom,
              child: MusicButton(music: _music),
            ),
          if (!_introGone)
            Positioned.fill(
              child: EnvelopeIntro(
                onOpening: () => unawaited(_music.play()),
                onRevealing: () => _opened.value = true,
                onOpened: () {
                  _opened.value = true;
                  setState(() => _introGone = true);
                },
              ),
            ),
          // Developer credit, above everything including the intro.
          Positioned(
            left: 0,
            right: 0,
            bottom: 6 + padding.bottom,
            child: const Center(child: DeveloperWatermark()),
          ),
        ],
      ),
    );
  }
}

class _ScrollProgress extends StatelessWidget {
  const _ScrollProgress({required this.controller});

  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          var p = 0.0;
          if (controller.hasClients &&
              controller.position.hasContentDimensions) {
            final max = controller.position.maxScrollExtent;
            p = max <= 0 ? 0 : (controller.offset / max).clamp(0, 1);
          }
          return Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: p,
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  gradient: Palette.goldFoil,
                  boxShadow: [
                    BoxShadow(
                      color: Palette.gold.withValues(alpha: 0.6),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
