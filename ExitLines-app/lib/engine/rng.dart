/// Seeded random numbers (mulberry32, same as the web version).
///
/// The same seed always gives the same numbers on every device, so a level
/// number always builds the same board.
class Rng {
  Rng(int seed) : _state = seed.toSigned(32);

  int _state;

  /// A number in [0, 1).
  double next() {
    _state = (_state + 0x6D2B79F5).toSigned(32);
    var t = _imul(_state ^ (_uint32(_state) >> 15), 1 | _state);
    t = (t + _imul(t ^ (_uint32(t) >> 7), 61 | t)).toSigned(32) ^ t;
    return _uint32(t ^ (_uint32(t) >> 14)) / 4294967296;
  }

  /// A whole number in [0, max).
  int nextInt(int max) => (next() * max).floor();

  /// Shuffles [list] in place (Fisher–Yates) and returns it.
  List<T> shuffle<T>(List<T> list) {
    for (var i = list.length - 1; i > 0; i--) {
      final j = nextInt(i + 1);
      final swap = list[i];
      list[i] = list[j];
      list[j] = swap;
    }
    return list;
  }

  static int _uint32(int x) => x & 0xFFFFFFFF;

  static int _imul(int a, int b) => (a * b).toSigned(32);
}
