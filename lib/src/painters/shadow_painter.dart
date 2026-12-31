import 'package:flutter/widgets.dart';

import '../themes/smart_tab_tokens.dart';

/// The shadows of [tokens] at [strength] times their elevation.
List<BoxShadow> shadowsOf(SmartTabTokens tokens, {double strength = 1}) {
  if (tokens.data.shadows case final shadows?) return shadows;
  final e = tokens.elevation * strength;
  if (e <= 0) return const [];
  return [
    BoxShadow(
      color: tokens.shadowColor.withValues(alpha: 0.05),
      blurRadius: e * 0.5,
      offset: Offset(0, e * 0.12),
    ),
    BoxShadow(
      color: tokens.shadowColor.withValues(alpha: 0.10),
      blurRadius: e * 2.4,
      spreadRadius: -e * 0.2,
      offset: Offset(0, e * 0.7),
    ),
  ];
}

/// Paints [shadows] around [shape]. With [cutOut], nothing is painted below the
/// shape, so that it can be translucent.
void paintShadows(
  Canvas canvas,
  RRect shape,
  List<BoxShadow> shadows, {
  double opacity = 1,
  bool cutOut = false,
}) {
  if (shadows.isEmpty) return;
  if (cutOut) {
    canvas
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(shape.outerRect.inflate(120))
          ..addRRect(shape),
      );
  }
  for (final shadow in shadows) {
    canvas.drawRRect(
      shape.shift(shadow.offset).inflate(shadow.spreadRadius),
      shadow.toPaint()
        ..color = shadow.color.withValues(alpha: shadow.color.a * opacity),
    );
  }
  if (cutOut) canvas.restore();
}

/// Paints [shadows] on the inside of [shape], as if it was pressed in.
void paintInnerShadows(Canvas canvas, RRect shape, List<BoxShadow> shadows) {
  canvas
    ..save()
    ..clipRRect(shape);
  for (final shadow in shadows) {
    canvas.drawPath(
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(shape.outerRect.inflate(60))
        ..addRRect(shape.shift(shadow.offset).deflate(shadow.spreadRadius)),
      shadow.toPaint(),
    );
  }
  canvas.restore();
}
