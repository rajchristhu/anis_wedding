import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

/// Background music (Muzumathi instrumental). Browsers only allow audio
/// after a tap, so it starts when the guest breaks the seal.
class Music extends ChangeNotifier {
  static const _asset = 'audio/muzumathi_instrumental.mp3';
  static const _volume = 0.6;
  static const _fadeIn = Duration(seconds: 3);

  final AudioPlayer _player = AudioPlayer();
  Timer? _fade;
  bool _playing = false;
  bool _prepared = false;

  /// Whether music is currently playing.
  bool get isPlaying => _playing;

  /// Starts (or resumes) the music with a gentle fade-in.
  Future<void> play() async {
    try {
      await _player.setVolume(0);
      if (!_prepared) {
        await _player.setReleaseMode(ReleaseMode.loop);
        await _player.play(AssetSource(_asset));
        _prepared = true;
      } else {
        await _player.resume();
      }
      _playing = true;
      _startFadeIn();
    } on Exception catch (e, s) {
      debugPrint('Music could not start: $e\n$s');
      _playing = false;
    }
    notifyListeners();
  }

  void _startFadeIn() {
    _fade?.cancel();
    const step = Duration(milliseconds: 100);
    final steps = _fadeIn.inMilliseconds ~/ step.inMilliseconds;
    var i = 0;
    _fade = Timer.periodic(step, (timer) {
      i++;
      final volume = _volume * (i / steps).clamp(0.0, 1.0);
      unawaited(
        _player.setVolume(volume).catchError((Object e) {
          debugPrint('Volume change failed: $e');
        }),
      );
      if (i >= steps) {
        timer.cancel();
      }
    });
  }

  /// Pauses the music.
  Future<void> pause() async {
    _fade?.cancel();
    await _player.pause();
    _playing = false;
    notifyListeners();
  }

  /// Toggles between playing and paused.
  Future<void> toggle() => _playing ? pause() : play();

  @override
  void dispose() {
    _fade?.cancel();
    unawaited(_player.dispose());
    super.dispose();
  }
}
