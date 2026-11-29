import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ProcessedLogo {
  const ProcessedLogo({
    required this.bytes,
    required this.contentType,
    required this.extension,
    required this.width,
    required this.height,
  });

  final Uint8List bytes;
  final String contentType;
  final String extension;
  final int width;
  final int height;
}

/// Verkleinert Logos auf max. 200x200 px (Seitenverhaeltnis bleibt erhalten)
/// und komprimiert sie auf <= 50 KB.
class TeamLogoProcessor {
  static const int maxDimension = 200;
  static const int maxBytes = 50 * 1024;

  static Future<ProcessedLogo> process(Uint8List input) {
    // compute() haelt das Decodieren/Encodieren vom UI-Thread fern.
    return compute(_processSync, input);
  }
}

ProcessedLogo _processSync(Uint8List input) {
  final decoded = img.decodeImage(input);
  if (decoded == null) {
    throw const FormatException('unsupported-image');
  }

  var image = img.bakeOrientation(decoded);

  if (image.width > TeamLogoProcessor.maxDimension ||
      image.height > TeamLogoProcessor.maxDimension) {
    image = image.width >= image.height
        ? img.copyResize(
            image,
            width: TeamLogoProcessor.maxDimension,
            interpolation: img.Interpolation.average,
          )
        : img.copyResize(
            image,
            height: TeamLogoProcessor.maxDimension,
            interpolation: img.Interpolation.average,
          );
  }

  // 1) Transparente Logos bevorzugt als PNG behalten, wenn sie klein genug sind.
  if (image.numChannels == 4) {
    final png = Uint8List.fromList(img.encodePng(image, level: 9));
    if (png.length <= TeamLogoProcessor.maxBytes) {
      return ProcessedLogo(
        bytes: png,
        contentType: 'image/png',
        extension: 'png',
        width: image.width,
        height: image.height,
      );
    }
    // Sonst auf weissen Hintergrund flachrechnen (JPEG kennt keine Transparenz).
    final background = img.Image(width: image.width, height: image.height);
    img.fill(background, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(background, image);
    image = background;
  }

  // 2) JPEG: erst Qualitaet senken, dann zusaetzlich die Pixelgroesse.
  for (final scale in const [1.0, 0.85, 0.7, 0.55, 0.4]) {
    final candidate = scale == 1.0
        ? image
        : img.copyResize(
            image,
            width: (image.width * scale).round().clamp(16, image.width),
            interpolation: img.Interpolation.average,
          );
    for (final quality in const [90, 80, 70, 60, 50, 40, 30]) {
      final jpg = Uint8List.fromList(img.encodeJpg(candidate, quality: quality));
      if (jpg.length <= TeamLogoProcessor.maxBytes) {
        return ProcessedLogo(
          bytes: jpg,
          contentType: 'image/jpeg',
          extension: 'jpg',
          width: candidate.width,
          height: candidate.height,
        );
      }
    }
  }

  throw const FormatException('image-too-large');
}
