/// Formats total seconds as MM:SS string.
///
/// Used by both the timer display widget and the platform title formatter.
String formatMMSS(int totalSeconds) {
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '${minutes.toString().padLeft(2, '0')}:'
      '${seconds.toString().padLeft(2, '0')}';
}
