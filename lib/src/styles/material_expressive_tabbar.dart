import 'dart:ui' show lerpDouble;

import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import '../utils/smart_tab_colors.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.materialExpressive`.
///
/// Each tab has a tonal shape with small corners. The indicator is a pill that
/// gets squarer on its way.
class MaterialExpressiveTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const MaterialExpressiveTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.spring;

  @override
  bool get hasSurface => false;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) =>
      baseTabTheme(input).copyWith(
        backgroundColor: input.scheme.secondaryContainer,
        unselectedColor: legibleOn(
          input.overrides.backgroundColor ?? input.scheme.secondaryContainer,
          input.scheme.onSecondaryContainer,
        ),
        padding: EdgeInsets.zero,
        tabPadding: const EdgeInsets.symmetric(horizontal: 18),
        spacing: 4,
        borderRadius: 12,
      );

  @override
  double indicatorRadius(SmartTabTokens tokens, TextDirection direction) =>
      tokens.data.indicatorRadius ?? tokens.height / 2;

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    final tokens = scene.tokens;
    final rects = scene.geometry.rects;
    final paint = Paint()..color = tokens.backgroundColor;
    // The outer corners are round, as in a connected button group.
    final small = Radius.circular(tokens.borderRadius);
    final large = Radius.circular(scene.indicatorRadius);
    for (final (i, rect) in rects.indexed) {
      final pill = Radius.lerp(small, large, scene.motion.progressOf(i))!;
      final start = i == 0 ? large : pill;
      final end = i == rects.length - 1 ? large : pill;
      final left = scene.rtl ? end : start;
      final right = scene.rtl ? start : end;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: left,
          bottomLeft: left,
          topRight: right,
          bottomRight: right,
        ).scaleRadii(),
        paint,
      );
    }
    paintIndicator(
      canvas,
      scene,
      SmartIndicatorLook(
        radius: lerpDouble(
          scene.indicatorRadius,
          tokens.borderRadius,
          scene.frame(rects).wave,
        ),
      ),
    );
  }
}
