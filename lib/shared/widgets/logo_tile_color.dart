import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';

/// A tile colour that suits a channel logo, read from the logo as already
/// shown at [width] pixels, so nothing is downloaded twice:
/// - a logo with its own background gets that background, to blend in;
/// - a light logo gets a dark tile, a dark or colourful logo a light one,
///   tinted with the logo's main colour when it has one.
///
/// Null when there is no logo or it fails to load.
final logoTileColorProvider =
    FutureProvider.family<Color?, ({String? url, int width})>(
        (ref, logo) async {
  final url = logo.url;
  if (url == null) return null;
  final pixels = await _pixels(
      ResizeImage.resizeIfNeeded(logo.width, null, NetworkImage(url)));
  return pixels == null ? null : _tileColor(pixels.$1, pixels.$2, pixels.$3);
});

/// The image's RGBA bytes, width and height.
Future<(ByteData, int, int)?> _pixels(ImageProvider provider) {
  final done = Completer<(ByteData, int, int)?>();
  final stream = provider.resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) async {
      stream.removeListener(listener);
      final image = info.image;
      final bytes = await image.toByteData();
      done.complete(bytes == null ? null : (bytes, image.width, image.height));
      info.dispose();
    },
    onError: (_, __) {
      stream.removeListener(listener);
      done.complete(null);
    },
  );
  stream.addListener(listener);
  return done.future;
}

Color? _tileColor(ByteData pixels, int width, int height) {
  // About 48 samples across is plenty to read a logo's colours.
  final step = math.max(1, math.max(width, height) ~/ 48);
  var edges = 0, solidEdges = 0, inked = 0;
  var edgeR = 0, edgeG = 0, edgeB = 0;
  var luminance = 0.0, hueX = 0.0, hueY = 0.0, colourful = 0.0;

  for (var y = 0; y < height; y += step) {
    for (var x = 0; x < width; x += step) {
      final i = (y * width + x) * 4;
      final r = pixels.getUint8(i);
      final g = pixels.getUint8(i + 1);
      final b = pixels.getUint8(i + 2);
      final a = pixels.getUint8(i + 3);
      if (x < step || y < step || x + step >= width || y + step >= height) {
        edges++;
        if (a > 240) {
          solidEdges++;
          edgeR += r;
          edgeG += g;
          edgeB += b;
        }
      }
      if (a < 128) continue;

      final colour = Color.fromARGB(255, r, g, b);
      inked++;
      luminance += colour.computeLuminance();
      final hsv = HSVColor.fromColor(colour);
      if (hsv.saturation > 0.35 && hsv.value > 0.3) {
        final angle = hsv.hue * math.pi / 180;
        hueX += math.cos(angle) * hsv.saturation;
        hueY += math.sin(angle) * hsv.saturation;
        colourful += hsv.saturation;
      }
    }
  }
  if (inked == 0) return null;

  if (solidEdges > edges * 0.9) {
    return Color.fromARGB(
        255, edgeR ~/ solidEdges, edgeG ~/ solidEdges, edgeB ~/ solidEdges);
  }
  final lightLogo = luminance / inked > 0.4;
  if (colourful < inked * 0.1) {
    return lightLogo ? AppPalette.dark.surface : AppPalette.light.surface;
  }
  final hue = (math.atan2(hueY, hueX) * 180 / math.pi + 360) % 360;
  return HSLColor.fromAHSL(
          1, hue, lightLogo ? 0.45 : 0.6, lightLogo ? 0.18 : 0.93)
      .toColor();
}
