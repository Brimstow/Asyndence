// Generates audio cue WAV files for PULSE breathing exercises.
// Run: dart run tools/generate_audio_cues.dart
import 'dart:io';
import 'dart:math';

void main() {
  final outputDir = Directory('assets/audio');
  if (!outputDir.existsSync()) outputDir.createSync(recursive: true);

  // Generate each cue with distinct frequency and envelope.
  _generateTone(
    path: '${outputDir.path}/phase_inhale.wav',
    frequency: 523.25, // C5 - bright, rising feel
    durationMs: 300,
    attackMs: 10,
    decayMs: 150,
  );

  _generateTone(
    path: '${outputDir.path}/phase_exhale.wav',
    frequency: 392.00, // G4 - lower, releasing feel
    durationMs: 350,
    attackMs: 15,
    decayMs: 200,
  );

  _generateTone(
    path: '${outputDir.path}/phase_hold.wav',
    frequency: 440.00, // A4 - steady, centered
    durationMs: 250,
    attackMs: 20,
    decayMs: 100,
  );

  _generateTone(
    path: '${outputDir.path}/session_start.wav',
    frequency: 659.25, // E5 - bright, attention-getting
    durationMs: 500,
    attackMs: 5,
    decayMs: 300,
  );

  _generateTone(
    path: '${outputDir.path}/session_complete.wav',
    frequency: 523.25, // C5
    frequency2: 659.25, // E5 - pleasant major third
    durationMs: 800,
    attackMs: 10,
    decayMs: 500,
  );

  _generateTone(
    path: '${outputDir.path}/wind_down.wav',
    frequency: 349.23, // F4 - gentle warning
    durationMs: 600,
    attackMs: 50,
    decayMs: 350,
  );

  print('Generated 6 WAV files in ${outputDir.path}');
}

void _generateTone({
  required String path,
  required double frequency,
  double? frequency2,
  required int durationMs,
  required int attackMs,
  required int decayMs,
}) {
  const sampleRate = 22050;
  final numSamples = (sampleRate * durationMs / 1000).round();
  final samples = <int>[];

  final random = Random(42); // deterministic for consistency

  for (var i = 0; i < numSamples; i++) {
    final t = i / sampleRate;

    // Envelope: attack → sustain → decay
    double envelope;
    final attackSamples = (sampleRate * attackMs / 1000).round();
    final decaySamples = (sampleRate * decayMs / 1000).round();
    final sustainEnd = numSamples - decaySamples;

    if (i < attackSamples) {
      envelope = i / attackSamples;
    } else if (i >= sustainEnd) {
      envelope = (numSamples - i) / decaySamples;
    } else {
      envelope = 1.0;
    }
    envelope = envelope.clamp(0.0, 1.0);

    // Generate sine wave with optional second frequency (chord)
    var sample = sin(2 * pi * frequency * t);
    if (frequency2 != null) {
      sample = sample * 0.6 + sin(2 * pi * frequency2 * t) * 0.4;
    }

    // Add subtle harmonics for a more bell-like timbre.
    sample += sin(2 * pi * frequency * 2 * t) * 0.15;
    sample += sin(2 * pi * frequency * 3 * t) * 0.05;

    // Apply envelope and convert to 16-bit signed integer.
    final value =
        (sample * envelope * 0.5 * 32767).round().clamp(-32768, 32767);
    samples.add(value);
  }

  // Write WAV file.
  final file = File(path);
  final bytes = <int>[];

  // WAV header (44 bytes)
  final dataLength = numSamples * 2; // 16-bit = 2 bytes per sample
  final fileSize = 36 + dataLength;

  // RIFF header
  bytes.addAll('RIFF'.codeUnits);
  bytes.addAll(_int32LittleEndian(fileSize));
  bytes.addAll('WAVE'.codeUnits);

  // fmt chunk
  bytes.addAll('fmt '.codeUnits);
  bytes.addAll(_int32LittleEndian(16)); // chunk size
  bytes.addAll(_int16LittleEndian(1)); // PCM format
  bytes.addAll(_int16LittleEndian(1)); // mono
  bytes.addAll(_int32LittleEndian(sampleRate));
  bytes.addAll(_int32LittleEndian(
      sampleRate * 2)); // byte rate (sampleRate * channels * bitsPerSample/8)
  bytes.addAll(
      _int16LittleEndian(2)); // block align (channels * bitsPerSample/8)
  bytes.addAll(_int16LittleEndian(16)); // bits per sample

  // data chunk
  bytes.addAll('data'.codeUnits);
  bytes.addAll(_int32LittleEndian(dataLength));

  for (final sample in samples) {
    bytes.addAll(_int16LittleEndian(sample));
  }

  file.writeAsBytesSync(bytes);
  print('  $path: ${file.lengthSync()} bytes, ${durationMs}ms, ${frequency}Hz'
      '${frequency2 != null ? '+${frequency2}Hz' : ''}');
}

List<int> _int32LittleEndian(int value) => [
      value & 0xFF,
      (value >> 8) & 0xFF,
      (value >> 16) & 0xFF,
      (value >> 24) & 0xFF,
    ];

List<int> _int16LittleEndian(int value) => [
      value & 0xFF,
      (value >> 8) & 0xFF,
    ];
