import 'line.dart';
import 'line_grid.dart';
import 'rng.dart';
import 'solver.dart';

/// Lines with an extra rule, by id.
class Specials {
  const Specials({this.ice = const {}, this.keys = const {}});

  static const none = Specials();

  /// Frozen lines: the first tap cracks the ice, the second sends the line out.
  final Set<int> ice;

  /// Locked line → the key line that must leave before it.
  final Map<int, int> keys;
}

/// Picks [iceCount] frozen and [lockCount] locked lines on a clearable board.
///
/// A key always comes before its locked line in one way of clearing the board.
/// That order still works with the locks on, so the board stays clearable.
Specials placeSpecials(List<Line> lines, int size, {required int iceCount, required int lockCount, required int seed}) {
  if (iceCount + lockCount == 0) return Specials.none;
  final rng = Rng(seed);
  final order = _clearingOrder(lines, size);
  final used = <int>{};

  final keys = <int, int>{};
  for (var tries = 0; tries < 100 && keys.length < lockCount && order.length > 4; tries++) {
    final lockedAt = order.length ~/ 3 + rng.nextInt(order.length - order.length ~/ 3);
    final locked = order[lockedAt];
    final key = order[rng.nextInt(lockedAt)];
    if (used.contains(locked) || used.contains(key)) continue;
    keys[locked] = key;
    used.addAll([locked, key]);
  }

  final free = rng.shuffle(order.where((id) => !used.contains(id)).toList());
  return Specials(ice: free.take(iceCount).toSet(), keys: keys);
}

/// Line ids in an order in which they can all leave.
List<int> _clearingOrder(List<Line> lines, int size) {
  final grid = LineGrid.of(size, lines);
  final order = <int>[];
  var left = lines;
  while (left.isNotEmpty) {
    final blocked = <Line>[];
    for (final line in left) {
      if (blockerOf(line, grid) == null) {
        grid.clear(line);
        order.add(line.id);
      } else {
        blocked.add(line);
      }
    }
    if (blocked.length == left.length) break;
    left = blocked;
  }
  return order;
}
