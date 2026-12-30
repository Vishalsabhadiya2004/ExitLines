import 'package:exit_lines/engine/rng.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('matches the web version for the same seed', () {
    // Reference values printed by the JS rng() in ExitLines-frontend.
    const expected = {
      1: [0.6270739405881613, 0.002735721180215478, 0.5274470399599522],
      11727: [0.15382342413067818, 0.07036398211494088, 0.3142999382689595],
      -5: [0.48384718922898173, 0.05296749505214393, 0.9390332337934524],
      123456789: [0.2577907438389957, 0.9707721115555614, 0.7853280142880976],
    };
    expected.forEach((seed, values) {
      final rng = Rng(seed);
      expect([rng.next(), rng.next(), rng.next()], values, reason: 'seed $seed');
    });
  });

  test('shuffle keeps every item', () {
    final list = List.generate(50, (i) => i);
    expect(Rng(7).shuffle(list.toList())..sort(), list);
  });
}
