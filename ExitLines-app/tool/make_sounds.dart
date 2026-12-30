// Writes the game's three short sound effects as WAV files, so no recorded
// audio is needed. Run from the app folder: dart run tool/make_sounds.dart
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

const _rate = 44100;

void main() {
  _write('slide', _sweep(from: 380, to: 900, seconds: 0.16, volume: 0.35));
  _write('bump', _sweep(from: 150, to: 70, seconds: 0.18, volume: 0.55));
  _write('win', [
    for (final (i, note) in [523.25, 659.25, 783.99, 1046.5].indexed)
      ..._tone(note, seconds: i == 3 ? 0.45 : 0.12, volume: 0.32),
  ]);
}

/// A soft sine glide from one pitch to another, fading out.
List<double> _sweep({required double from, required double to, required double seconds, required double volume}) {
  final n = (seconds * _rate).round();
  final samples = <double>[];
  var phase = 0.0;
  for (var i = 0; i < n; i++) {
    final t = i / n;
    phase += 2 * pi * (from + (to - from) * t) / _rate;
    samples.add(sin(phase) * volume * _envelope(t));
  }
  return samples;
}

/// One bell-like note with a quiet octave above it.
List<double> _tone(double hz, {required double seconds, required double volume}) {
  final n = (seconds * _rate).round();
  return [
    for (var i = 0; i < n; i++)
      (sin(2 * pi * hz * i / _rate) + 0.3 * sin(4 * pi * hz * i / _rate)) * volume * _envelope(i / n) / 1.3,
  ];
}

/// Quick fade in (no click), smooth fade out.
double _envelope(double t) => min(1.0, t * 40) * (1 - t) * (1 - t);

void _write(String name, List<double> samples) {
  final data = ByteData(44 + samples.length * 2);
  void text(int at, String s) {
    for (final (i, c) in s.codeUnits.indexed) {
      data.setUint8(at + i, c);
    }
  }

  text(0, 'RIFF');
  data.setUint32(4, 36 + samples.length * 2, Endian.little);
  text(8, 'WAVEfmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little) // PCM
    ..setUint16(22, 1, Endian.little) // mono
    ..setUint32(24, _rate, Endian.little)
    ..setUint32(28, _rate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  text(36, 'data');
  data.setUint32(40, samples.length * 2, Endian.little);
  for (final (i, s) in samples.indexed) {
    data.setInt16(44 + i * 2, (s.clamp(-1.0, 1.0) * 32767).round(), Endian.little);
  }
  File('assets/sounds/$name.wav')
    ..createSync(recursive: true)
    ..writeAsBytesSync(data.buffer.asUint8List());
}
