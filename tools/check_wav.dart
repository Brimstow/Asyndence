// ignore_for_file: avoid_print
import 'dart:io';

void main() {
  final b = File('assets/audio/session_start.wav').readAsBytesSync();
  print('RIFF: ${String.fromCharCodes(b.sublist(0, 4))}');
  print('WAVE: ${String.fromCharCodes(b.sublist(8, 12))}');
  print('fmt : ${String.fromCharCodes(b.sublist(12, 16))}');
  print('data: ${String.fromCharCodes(b.sublist(36, 40))}');
  print('Format (1=PCM): ${b[20] | (b[21] << 8)}');
  print('Channels: ${b[22] | (b[23] << 8)}');
  print('SampleRate: ${b[24] | (b[25] << 8) | (b[26] << 16) | (b[27] << 24)}');
  print('BitsPerSample: ${b[34] | (b[35] << 8)}');
  print('Total bytes: ${b.length}');
  print('Data bytes: ${b[40] | (b[41] << 8) | (b[42] << 16) | (b[43] << 24)}');
}
