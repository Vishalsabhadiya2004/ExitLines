import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';

final albumProvider = NotifierProvider<AlbumController, Set<String>>(AlbumController.new);

/// Ids of the shapes the player has solved; each one is a sticker in the album.
class AlbumController extends Notifier<Set<String>> {
  static const _key = 'album.stickers';

  @override
  Set<String> build() => (ref.watch(sharedPreferencesProvider).getStringList(_key) ?? const []).toSet();

  /// Adds the sticker; returns true if it is new.
  bool collect(String shapeId) {
    if (state.contains(shapeId)) return false;
    state = {...state, shapeId};
    ref.read(sharedPreferencesProvider).setStringList(_key, state.toList());
    return true;
  }
}
