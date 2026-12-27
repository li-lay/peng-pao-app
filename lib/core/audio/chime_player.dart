import 'package:audioplayers/audioplayers.dart';

/// Plays the bundled phase-end chime.
///
/// Playback is best-effort: failures are swallowed so audio problems never
/// interrupt the timer.
class ChimePlayer {
  ChimePlayer({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  /// Path relative to the `assets/` folder used by [AudioCache]'s default
  /// prefix, i.e. `assets/sounds/chime.wav`.
  static const String assetPath = 'sounds/chime.wav';

  final AudioPlayer _player;

  Future<void> play() async {
    try {
      await _player.stop();
      await _player.play(AssetSource(assetPath));
    } on Object {
      // Ignore: a failed chime must not throw into the timer.
    }
  }

  Future<void> dispose() async {
    try {
      await _player.dispose();
    } on Object {
      // Ignore: disposal is best-effort.
    }
  }
}
