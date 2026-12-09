import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

/// Background waltz. Browsers only allow audio after a tap, so it starts
/// when the guest breaks the seal.
class Music extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  bool _playing = false;
  bool _prepared = false;

  /// Whether music is currently playing.
  bool get isPlaying => _playing;

  /// Starts (or resumes) the music.
  Future<void> play() async {
    try {
      if (!_prepared) {
        await _player.setReleaseMode(ReleaseMode.loop);
        await _player.setVolume(0.55);
        await _player.play(AssetSource('audio/wedding_waltz.mp3'));
        _prepared = true;
      } else {
        await _player.resume();
      }
      _playing = true;
    } on Exception catch (e, s) {
      debugPrint('Music could not start: $e\n$s');
      _playing = false;
    }
    notifyListeners();
  }

  /// Pauses the music.
  Future<void> pause() async {
    await _player.pause();
    _playing = false;
    notifyListeners();
  }

  /// Toggles between playing and paused.
  Future<void> toggle() => _playing ? pause() : play();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
