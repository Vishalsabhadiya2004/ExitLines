/// A duration in milliseconds as minutes and seconds, such as "1:05".
String formatTime(int ms) {
  final seconds = ms ~/ 1000;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
