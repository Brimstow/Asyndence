import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:asyndence/core/platform/icon_render_spec.dart';

/// Icon dimensions in pixels. 32x32 is the standard Windows taskbar icon size.
const int kIconSize = 32;
const double _iconSizeD = 32.0;

/// Renders a 32x32 PNG icon from an [IconRenderSpec].
///
/// The icon contains:
/// - Dark circular background (#121212)
/// - Track ring (#2A2A2A, 3px stroke)
/// - Progress arc from 12 o'clock in the phase color
/// - Centered countdown text in white
///
/// If [spec.isDimmed] the arc opacity is reduced to 40%.
Future<Uint8List> renderIconPng(IconRenderSpec spec) async {
  const size = _iconSizeD;
  const center = ui.Offset(size / 2, size / 2);
  const radius = (size - 6) / 2; // 3px stroke → 3px inset from edge

  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);

  // 1. Dark circular background
  canvas.drawCircle(
    center,
    size / 2,
    ui.Paint()..color = const ui.Color(0xFF121212),
  );

  // 2. Track ring (full circle, dim grey)
  canvas.drawCircle(
    center,
    radius,
    ui.Paint()
      ..color = const ui.Color(0xFF2A2A2A)
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 3.0,
  );

  // 3. Progress arc from 12 o'clock
  if (spec.progress > 0.0) {
    final baseColor = ui.Color(spec.phaseColor);
    final arcColor = spec.isDimmed
        ? baseColor.withValues(alpha: 0.4)
        : baseColor;
    canvas.drawArc(
      ui.Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // start at 12 o'clock
      2 * math.pi * spec.progress,
      false,
      ui.Paint()
        ..color = arcColor
        ..style = ui.PaintingStyle.stroke
        ..strokeWidth = 3.0
        ..strokeCap = ui.StrokeCap.round,
    );
  }

  // 4. Centered countdown text
  final paragraphBuilder =
      ui.ParagraphBuilder(
          ui.ParagraphStyle(
            textAlign: ui.TextAlign.center,
            fontSize: spec.displayText.length <= 2 ? 13.0 : 11.0,
            fontWeight: ui.FontWeight.bold,
          ),
        )
        ..pushStyle(ui.TextStyle(color: const ui.Color(0xFFF5F5F5)))
        ..addText(spec.displayText);

  final paragraph = paragraphBuilder.build()
    ..layout(const ui.ParagraphConstraints(width: size));

  // Vertically center the text
  final textY = (size - paragraph.height) / 2;
  canvas.drawParagraph(paragraph, ui.Offset(0, textY));

  // 5. Convert to PNG bytes
  final picture = recorder.endRecording();
  final image = await picture.toImage(kIconSize, kIconSize);
  final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();

  if (byteData == null) {
    throw StateError('Failed to encode icon as PNG');
  }

  return byteData.buffer.asUint8List();
}
