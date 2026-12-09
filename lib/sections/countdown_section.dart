import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/wedding_details.dart';
import '../theme/palette.dart';
import '../widgets/common.dart';
import '../widgets/reveal.dart';

/// Live countdown to the wedding ceremony with rolling digits.
class CountdownSection extends StatefulWidget {
  /// Creates the countdown.
  const CountdownSection({super.key});

  @override
  State<CountdownSection> createState() => _CountdownSectionState();
}

class _CountdownSectionState extends State<CountdownSection> {
  late Timer _timer;
  late Duration _left = _remaining();

  Duration _remaining() {
    final d = Wedding.weddingMomentUtc.difference(DateTime.now().toUtc());
    return d.isNegative ? Duration.zero : d;
  }

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _left = _remaining());
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _left == Duration.zero;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 16),
      child: Column(
        children: [
          const SectionHeader(
            title: 'Counting Down to Forever',
            kicker: 'The big day',
          ),
          const SizedBox(height: 26),
          if (done)
            Reveal(
              child: Text(
                'Just married!  Thank you for celebrating with us.',
                textAlign: TextAlign.center,
                style: TextStyles.body.copyWith(fontSize: 22),
              ),
            )
          else
            Reveal(
              child: Semantics(
                liveRegion: false,
                label:
                    '${_left.inDays} days, ${_left.inHours % 24} hours, '
                    '${_left.inMinutes % 60} minutes to the wedding',
                excludeSemantics: true,
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _Tile(value: _left.inDays, label: 'Days'),
                    _Tile(value: _left.inHours % 24, label: 'Hours'),
                    _Tile(value: _left.inMinutes % 60, label: 'Minutes'),
                    _Tile(value: _left.inSeconds % 60, label: 'Seconds'),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 22),
          Reveal(
            child: Text(
              'Thursday · 24 December 2026 · 10:00 AM',
              textAlign: TextAlign.center,
              style: TextStyles.body.copyWith(
                color: Palette.champagne,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 76,
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Palette.wine, Palette.night],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Palette.gold.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: Palette.gold.withValues(alpha: 0.15),
            blurRadius: 16,
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRect(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              transitionBuilder: (child, animation) {
                final incoming = child.key == ValueKey(value);
                final offset =
                    Tween<Offset>(
                      begin: Offset(0, incoming ? -1 : 1),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeOutBack,
                      ),
                    );
                return SlideTransition(
                  position: offset,
                  child: FadeTransition(opacity: animation, child: child),
                );
              },
              child: Text(
                value.toString().padLeft(2, '0'),
                key: ValueKey(value),
                style: const TextStyle(
                  fontFamily: Fonts.caps,
                  fontSize: 32,
                  color: Palette.gold,
                  fontWeight: FontWeight.w700,
                  height: 1.1,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: TextStyles.caps.copyWith(fontSize: 9, letterSpacing: 1.5),
          ),
        ],
      ),
    );
  }
}
