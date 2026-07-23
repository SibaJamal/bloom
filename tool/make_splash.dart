// Builds the padded splash image (assets/images/app_icon_splash.png).
//
// The Android 12+ splash screen shows the icon inside a fixed circular window
// (~2/3 of the icon canvas). A full-bleed plant therefore looks oversized and
// clipped. This composes the plant onto a transparent 1152x1152 canvas, small
// enough that its bounding box fits inside that circle with margin.
//
// Run: dart run tool/make_splash.dart
import 'dart:io';

import 'package:image/image.dart' as img;

const _size = 1152; // Android 12 splash icon canvas.
const _scale = 0.44; // Plant occupies ~44% -> fits the ~768px safe circle.

void main() {
  final plant = img.decodePng(
    File('assets/images/app_icon.png').readAsBytesSync(),
  );
  if (plant == null) {
    stderr.writeln('Could not decode assets/images/app_icon.png');
    exit(1);
  }

  final canvas = img.Image(width: _size, height: _size, numChannels: 4);
  img.fill(canvas, color: img.ColorRgba8(0, 0, 0, 0));

  final target = (_size * _scale).round();
  final resized = img.copyResize(
    plant,
    width: target,
    height: target,
    interpolation: img.Interpolation.cubic,
  );
  final offset = ((_size - target) / 2).round();
  img.compositeImage(canvas, resized, dstX: offset, dstY: offset);

  File('assets/images/app_icon_splash.png')
      .writeAsBytesSync(img.encodePng(canvas));
  stdout.writeln('Wrote assets/images/app_icon_splash.png');
}
