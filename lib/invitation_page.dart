import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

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
import 'widgets/live_section.dart';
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
  bool _precached = false;

  // The page is drawn once at start-up (so the artwork is decoded and on the
  // GPU), then kept off screen while the intro covers it, so each intro
  // frame only has to draw the intro itself.
  bool _pageShown = true;

  //
  // That first full draw is heavy (about half a second on a mid-range
  // phone), so the HTML loading screen stays up until it is done: guests
  // then meet doors that respond at once instead of a frozen screen.
  Future<void> _primeThenHidePage() async {
    try {
      await precacheImage(
        const ResizeImage(
          AssetImage('assets/images/save_the_date.webp'),
          width: 1100,
        ),
        context,
      );
      await Future<void>.delayed(const Duration(milliseconds: 400));
      if (mounted && !_opened.value) {
        setState(() => _pageShown = false);
        // Let the lighter, intro-only frame reach the screen first.
        await WidgetsBinding.instance.endOfFrame;
        await WidgetsBinding.instance.endOfFrame;
      }
    } finally {
      _hideLoadingScreen();
    }
  }

  /// Fades out the HTML loading screen (see web/index.html).
  static void _hideLoadingScreen() {
    try {
      if (globalContext.has('weddingReady')) {
        globalContext.callMethod<JSAny?>('weddingReady'.toJS);
      }
    } on Object catch (e) {
      debugPrint('Loading screen not hidden: $e');
    }
  }

  void _showPage() {
    _opened.value = true;
    if (!_pageShown) {
      setState(() => _pageShown = true);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precached) {
      _precached = true;
      unawaited(_primeThenHidePage());
      // Play straight away where the browser allows it; elsewhere the
      // first tap starts it.
      if (Music.canAutoplay) {
        unawaited(_music.autoStart());
      }
    }
  }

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
      // The first tap anywhere starts the music if the browser blocked it
      // on load (unless the guest has muted it).
      body: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerUp: (_) => unawaited(_music.autoStart()),
        child: Stack(
          children: [
            const Positioned.fill(child: DamaskBackground()),
            // The page behind the intro stays frozen (no tickers) until the
            // curtains start to part, so the opening animation runs smoothly.
            Positioned.fill(
              child: ValueListenableBuilder<bool>(
                valueListenable: _opened,
                builder: (context, opened, child) => Offstage(
                  offstage: !_pageShown,
                  child: TickerMode(enabled: opened, child: child!),
                ),
                child: RepaintBoundary(
                  child: Scrollbar(
                    controller: _scroll,
                    child: SingleChildScrollView(
                      controller: _scroll,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 580),
                          child: Column(
                            children: [
                              LiveSection(child: HeroSection(opened: _opened)),
                              const LiveSection(child: CoupleSection()),
                              const LiveSection(child: ScratchSection()),
                              const LiveSection(child: CountdownSection()),
                              const LiveSection(child: EventsSection()),
                              const LiveSection(child: CalendarSection()),
                              const LiveSection(child: GuestbookSection()),
                              const LiveSection(child: FooterSection()),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: ValueListenableBuilder<bool>(
                valueListenable: _opened,
                builder: (context, opened, child) =>
                    opened ? child! : const SizedBox.shrink(),
                child: const PetalRain(),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _ScrollProgress(controller: _scroll),
            ),
            if (!_introGone)
              Positioned.fill(
                child: EnvelopeIntro(
                  onOpening: () => unawaited(_music.autoStart()),
                  onRevealing: _showPage,
                  onOpened: () {
                    _showPage();
                    setState(() => _introGone = true);
                  },
                ),
              ),
            // Shown from the first moment so guests can mute at any time.
            Positioned(
              right: 18,
              bottom: 18 + padding.bottom,
              child: MusicButton(music: _music),
            ),
          ],
        ),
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
