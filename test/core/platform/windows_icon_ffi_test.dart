import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:asyndence/core/platform/windows_icon_ffi.dart';

void main() {
  // Minimal valid PNG: 8-byte signature + IHDR + IEND.
  // We only need the ICO wrapper to be structurally correct.
  final fakePng = Uint8List.fromList([
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG signature
    0x00, 0x00, 0x00, 0x00, // dummy payload
  ]);

  group('wrapPngInIco', () {
    test('total length = 22 + PNG length', () {
      final ico = wrapPngInIco(fakePng);
      expect(ico.length, 22 + fakePng.length);
    });

    test('header: reserved=0, type=1, count=1', () {
      final ico = wrapPngInIco(fakePng);
      final bd = ByteData.sublistView(ico);
      expect(bd.getUint16(0, Endian.little), 0); // reserved
      expect(bd.getUint16(2, Endian.little), 1); // type = ICO
      expect(bd.getUint16(4, Endian.little), 1); // image count
    });

    test('directory entry has correct width/height', () {
      final ico = wrapPngInIco(fakePng, width: 32, height: 32);
      expect(ico[6], 32); // width
      expect(ico[7], 32); // height
    });

    test('width=256 stored as 0', () {
      final ico = wrapPngInIco(fakePng, width: 256, height: 256);
      expect(ico[6], 0);
      expect(ico[7], 0);
    });

    test('data offset points to byte 22', () {
      final ico = wrapPngInIco(fakePng);
      final bd = ByteData.sublistView(ico);
      expect(bd.getUint32(18, Endian.little), 22);
    });

    test('image data size matches PNG length', () {
      final ico = wrapPngInIco(fakePng);
      final bd = ByteData.sublistView(ico);
      expect(bd.getUint32(14, Endian.little), fakePng.length);
    });

    test('PNG payload is appended verbatim after header', () {
      final ico = wrapPngInIco(fakePng);
      final payload = ico.sublist(22);
      expect(payload, equals(fakePng));
    });

    test('bits per pixel is 32', () {
      final ico = wrapPngInIco(fakePng);
      final bd = ByteData.sublistView(ico);
      expect(bd.getUint16(12, Endian.little), 32);
    });
  });
}
