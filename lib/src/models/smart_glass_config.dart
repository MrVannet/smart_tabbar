import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';

/// The look of the glass in `SmartTabStyle.liquidGlass`.
@immutable
class SmartGlassConfig {
  /// Creates a look.
  const SmartGlassConfig({
    this.blur = 18,
    this.opacity = 0.32,
    this.tint,
    this.highlight = 0.6,
    this.reflection = 0.5,
    this.quality = SmartGlassQuality.auto,
  }) : assert(blur >= 0, 'blur must not be negative'),
       assert(opacity >= 0 && opacity <= 1, 'opacity is from 0 to 1'),
       assert(highlight >= 0 && highlight <= 1, 'highlight is from 0 to 1'),
       assert(reflection >= 0 && reflection <= 1, 'reflection is from 0 to 1');

  /// How much the page behind is blurred.
  final double blur;

  /// How much of the tint covers the page behind.
  final double opacity;

  /// The colour of the glass. Defaults to white, or nearly black in dark mode.
  final Color? tint;

  /// The strength of the light on the surface.
  final double highlight;

  /// The strength of the light on the edge.
  final double reflection;

  /// How much work the glass may cause.
  final SmartGlassQuality quality;

  /// A copy with other values.
  SmartGlassConfig copyWith({
    double? blur,
    double? opacity,
    Color? tint,
    double? highlight,
    double? reflection,
    SmartGlassQuality? quality,
  }) => SmartGlassConfig(
    blur: blur ?? this.blur,
    opacity: opacity ?? this.opacity,
    tint: tint ?? this.tint,
    highlight: highlight ?? this.highlight,
    reflection: reflection ?? this.reflection,
    quality: quality ?? this.quality,
  );

  /// A look between [a] and [b].
  static SmartGlassConfig? lerp(
    SmartGlassConfig? a,
    SmartGlassConfig? b,
    double t,
  ) {
    if (a == null || b == null) return t < 0.5 ? a : b;
    return SmartGlassConfig(
      blur: lerpDouble(a.blur, b.blur, t)!,
      opacity: lerpDouble(a.opacity, b.opacity, t)!,
      tint: Color.lerp(a.tint, b.tint, t),
      highlight: lerpDouble(a.highlight, b.highlight, t)!,
      reflection: lerpDouble(a.reflection, b.reflection, t)!,
      quality: t < 0.5 ? a.quality : b.quality,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SmartGlassConfig &&
      other.blur == blur &&
      other.opacity == opacity &&
      other.tint == tint &&
      other.highlight == highlight &&
      other.reflection == reflection &&
      other.quality == quality;

  @override
  int get hashCode =>
      Object.hash(blur, opacity, tint, highlight, reflection, quality);
}
