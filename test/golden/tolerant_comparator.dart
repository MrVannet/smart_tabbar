import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

/// Accepts the faint anti-aliasing differences between machines.
///
/// An image fails if its size changed, if any pixel is off by more than
/// [maxDelta] in a channel, or if more than [maxNoticeable] of its pixels are
/// off by more than [noticeableDelta].
///
/// Khmer text differs most between macOS versions: by up to 99 in a channel and
/// 0.1% of the pixels. Moving a bar by one pixel changes about 4%.
class TolerantComparator extends LocalFileComparator {
  /// Creates a comparator for the golden files next to [testFile].
  TolerantComparator(super.testFile);

  static const int maxDelta = 112;
  static const int noticeableDelta = 16;
  static const double maxNoticeable = 0.0015;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final file = File.fromUri(basedir.resolveUri(golden));
    if (file.existsSync() &&
        await isClose(imageBytes, await file.readAsBytes())) {
      return true;
    }
    // Reports the failure and writes the difference images.
    return super.compare(imageBytes, golden);
  }

  /// Whether two encoded images are the same within the limits.
  static Future<bool> isClose(Uint8List a, Uint8List b) async {
    final (widthA, heightA, first) = await _decode(a);
    final (widthB, heightB, second) = await _decode(b);
    if (widthA != widthB || heightA != heightB) return false;
    var noticeable = 0;
    for (var i = 0; i < first.length; i += 4) {
      var delta = 0;
      for (var c = i; c < i + 4; c++) {
        delta = math.max(delta, (first[c] - second[c]).abs());
      }
      if (delta > maxDelta) return false;
      if (delta > noticeableDelta) noticeable++;
    }
    return noticeable <= widthA * heightA * maxNoticeable;
  }

  static Future<(int, int, Uint8List)> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    final image = (await codec.getNextFrame()).image;
    final data = await image.toByteData();
    final result = (image.width, image.height, data!.buffer.asUint8List());
    image.dispose();
    codec.dispose();
    return result;
  }
}
