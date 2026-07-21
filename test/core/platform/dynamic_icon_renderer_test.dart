import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/platform/dynamic_icon_renderer.dart';
import 'package:asyndence/core/platform/icon_render_spec.dart';

void main() {
  const focusSpec = IconRenderSpec(
    progress: 0.5,
    phaseColor: 0xFFFF6B35,
    displayText: '25',
    isDimmed: false,
  );

  const breakSpec = IconRenderSpec(
    progress: 0.75,
    phaseColor: 0xFF4ECDC4,
    displayText: ':15',
    isDimmed: false,
  );

  const dimmedSpec = IconRenderSpec(
    progress: 0.5,
    phaseColor: 0xFFFF6B35,
    displayText: '25',
    isDimmed: true,
  );

  const zeroProgress = IconRenderSpec(
    progress: 0.0,
    phaseColor: 0xFFFF6B35,
    displayText: '90',
    isDimmed: false,
  );

  const fullProgress = IconRenderSpec(
    progress: 1.0,
    phaseColor: 0xFF4ECDC4,
    displayText: ':00',
    isDimmed: false,
  );

  group('renderIconPng', () {
    test('returns valid PNG bytes for focus spec', () async {
      final bytes = await renderIconPng(focusSpec);

      // PNG magic bytes: 137 80 78 71 13 10 26 10
      expect(bytes.length, greaterThan(8));
      expect(bytes[0], 0x89); // \x89
      expect(bytes[1], 0x50); // P
      expect(bytes[2], 0x4E); // N
      expect(bytes[3], 0x47); // G
    });

    test('returns valid PNG bytes for break spec', () async {
      final bytes = await renderIconPng(breakSpec);
      expect(bytes[0], 0x89);
      expect(bytes[1], 0x50);
      expect(bytes[2], 0x4E);
      expect(bytes[3], 0x47);
    });

    test('returns valid PNG for dimmed spec', () async {
      final bytes = await renderIconPng(dimmedSpec);
      expect(bytes.length, greaterThan(8));
      expect(bytes[0], 0x89);
    });

    test('returns valid PNG for zero progress', () async {
      final bytes = await renderIconPng(zeroProgress);
      expect(bytes.length, greaterThan(8));
      expect(bytes[0], 0x89);
    });

    test('returns valid PNG for full progress', () async {
      final bytes = await renderIconPng(fullProgress);
      expect(bytes.length, greaterThan(8));
      expect(bytes[0], 0x89);
    });

    test('PNG contains IHDR chunk with 32x32 dimensions', () async {
      final bytes = await renderIconPng(focusSpec);

      // IHDR chunk starts at byte 8 (after PNG signature)
      // Bytes 8-11: chunk length
      // Bytes 12-15: "IHDR"
      // Bytes 16-19: width (big-endian 32-bit)
      // Bytes 20-23: height (big-endian 32-bit)
      expect(bytes[12], 0x49); // I
      expect(bytes[13], 0x48); // H
      expect(bytes[14], 0x44); // D
      expect(bytes[15], 0x52); // R

      // Width = 32 = 0x00000020
      final width =
          (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
      final height =
          (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
      expect(width, 32);
      expect(height, 32);
    });

    test('different specs produce different bytes', () async {
      final focusBytes = await renderIconPng(focusSpec);
      final breakBytes = await renderIconPng(breakSpec);
      // Different colors and progress should yield different images
      expect(focusBytes, isNot(equals(breakBytes)));
    });
  });
}
