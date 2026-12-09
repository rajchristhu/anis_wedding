import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/music.dart';
import '../theme/palette.dart';

/// Floating gold disc that spins while the music plays.
class MusicButton extends StatefulWidget {
  /// Creates the button for [music].
  const MusicButton({required this.music, super.key});

  /// The music to control.
  final Music music;

  @override
  State<MusicButton> createState() => _MusicButtonState();
}

class _MusicButtonState extends State<MusicButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void initState() {
    super.initState();
    widget.music.addListener(_sync);
  }

  void _sync() {
    if (widget.music.isPlaying && !MediaQuery.disableAnimationsOf(context)) {
      _spin.repeat();
    } else {
      _spin.stop();
    }
    setState(() {});
  }

  @override
  void dispose() {
    widget.music.removeListener(_sync);
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playing = widget.music.isPlaying;
    return Semantics(
      button: true,
      label: playing ? 'Pause music' : 'Play music',
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => unawaited(widget.music.toggle()),
          child: RotationTransition(
            turns: _spin,
            child: RepaintBoundary(
              child: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: Palette.goldFoil,
                  boxShadow: [
                    BoxShadow(
                      color: Palette.gold.withValues(
                        alpha: playing ? 0.6 : 0.2,
                      ),
                      blurRadius: playing ? 12 : 6,
                    ),
                  ],
                ),
                child: Icon(
                  playing ? Icons.music_note : Icons.music_off,
                  color: Palette.maroon,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
