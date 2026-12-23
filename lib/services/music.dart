import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:audioplayers/audioplayers.dart';
import 'package:material_ui/material_ui.dart';

/// Background music (Saayaali, trimmed to start at 0:17).
///
/// It tries to start as soon as the page opens. Most browsers block sound
/// until the guest touches the page, so [autoStart] is also called on the
/// first tap anywhere. Once the guest mutes, it stays muted until they
/// press play again.
class Music extends ChangeNotifier {
  static const _asset = 'audio/saayaali.mp3';
  static const _volume = 0.6;
  static const _fadeIn = Duration(seconds: 3);

  final AudioPlayer _player = AudioPlayer();
  Timer? _fade;
  bool _playing = false;
  bool _prepared = false;
  bool _busy = false;
  bool _userMuted = false;

  /// Whether music is currently playing.
  bool get isPlaying => _playing;

  /// Whether the browser lets audio start before the guest taps the page.
  ///
  /// Asking only when allowed matters: an attempt the browser blocks leaves
  /// a suspended audio context behind and never completes.
  static bool get canAutoplay {
    try {
      final nav = globalContext['navigator']! as JSObject;
      if (!nav.has('getAutoplayPolicy')) {
        return false;
      }
      String policy(String type) => (nav.callMethod<JSString>(
        'getAutoplayPolicy'.toJS,
        type.toJS,
      )).toDart;
      return policy('mediaelement') == 'allowed' &&
          policy('audiocontext') == 'allowed';
    } on Object catch (_) {
      return false;
    }
  }

  /// Starts the music unless it is already playing or the guest muted it.
  Future<void> autoStart() async {
    if (_userMuted || _playing || _busy) {
      return;
    }
    await play();
  }

  /// Starts (or resumes) the music with a gentle fade-in.
  Future<void> play() async {
    if (_busy) {
      return;
    }
    _busy = true;
    try {
      await () async {
        await _player.setVolume(0);
        if (!_prepared) {
          await _player.setReleaseMode(ReleaseMode.loop);
          await _player.play(AssetSource(_asset));
          _prepared = true;
        } else {
          await _player.resume();
        }
      }().timeout(const Duration(seconds: 6));
      _playing = true;
      _startFadeIn();
    } on Object catch (e) {
      // Usually the browser blocking sound before the first tap; the next
      // tap tries again.
      debugPrint('Music could not start yet: $e');
      _playing = false;
    } finally {
      _busy = false;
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

  /// Toggles between playing and paused; remembers the guest's choice.
  Future<void> toggle() {
    _userMuted = _playing;
    return _playing ? pause() : play();
  }

  @override
  void dispose() {
    _fade?.cancel();
    unawaited(_player.dispose());
    super.dispose();
  }
}
