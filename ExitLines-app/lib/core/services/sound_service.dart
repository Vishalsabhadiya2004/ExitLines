import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'platform.dart';

/// Short game sounds, made by tool/make_sounds.dart into assets/sounds/.
enum GameSound {
  slide(Duration(milliseconds: 600)),
  bump(Duration(milliseconds: 600)),
  win(Duration(seconds: 4));

  const GameSound(this.length);

  /// Comfortably longer than the recording; its player is free again after this.
  final Duration length;
}

final soundServiceProvider = Provider<SoundService>((ref) => SoundService()..load());

/// Plays [GameSound]s with low latency, over whatever music the player has on.
/// Silent until [load] has finished, and if it fails.
class SoundService {
  final _pools = <GameSound, AudioPool>{};

  Future<void> load() async {
    if (!isPhone) return;
    try {
      for (final sound in GameSound.values) {
        _pools[sound] = await AudioPool.create(
          source: AssetSource('sounds/${sound.name}.wav'),
          maxPlayers: 3,
          playerMode: PlayerMode.lowLatency,
          audioContext: AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
        );
      }
    } on Exception catch (error) {
      debugPrint('Sounds are off: $error');
    }
  }

  Future<void> play(GameSound sound) async {
    try {
      final stop = await _pools[sound]?.start();
      // Low-latency players never report that they finished, so hand them back here.
      if (stop != null) Timer(sound.length, () => stop().ignore());
    } on Exception catch (error) {
      debugPrint('Could not play ${sound.name}: $error');
    }
  }
}
