import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/sound_service.dart';
import '../settings/settings_controller.dart';

final gameFeedbackProvider = Provider<GameFeedback>(GameFeedback.new);

/// Sound and vibration for game moments, following the player's settings.
class GameFeedback {
  const GameFeedback(this._ref);

  final Ref _ref;

  void lineLeft() => _play(GameSound.slide, HapticFeedback.selectionClick);

  void blocked() => _play(GameSound.bump, HapticFeedback.heavyImpact);

  void won() => _play(GameSound.win, HapticFeedback.mediumImpact);

  void _play(GameSound sound, Future<void> Function() vibrate) {
    final settings = _ref.read(settingsProvider);
    if (settings.sound) _ref.read(soundServiceProvider).play(sound);
    if (settings.vibration) vibrate();
  }
}
