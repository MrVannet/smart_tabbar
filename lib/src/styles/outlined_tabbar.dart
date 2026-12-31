import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.outlined`.
class OutlinedTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const OutlinedTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.slide;

  @override
  bool get hasSurface => false;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) =>
      baseTabTheme(input).copyWith(
        backgroundColor: const Color(0x00000000),
        selectedColor: input.accent,
        height: 48,
        padding: EdgeInsets.zero,
        spacing: 8,
        borderRadius: 14,
        borderWidth: 1.2,
      );

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    final tokens = scene.tokens;
    final fill = Paint()..color = tokens.backgroundColor;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tokens.borderWidth
      ..color = tokens.borderColor;
    for (final rect in scene.geometry.rects) {
      final shape = RRect.fromRectAndRadius(
        rect,
        Radius.circular(math.min(tokens.borderRadius, rect.shortestSide / 2)),
      );
      canvas.drawRRect(shape, fill);
      if (tokens.borderWidth > 0) {
        canvas.drawRRect(shape.deflate(tokens.borderWidth / 2), line);
      }
    }
    paintIndicator(
      canvas,
      scene,
      SmartIndicatorLook(
        color: tokens.indicatorShape == SmartIndicatorShape.fill
            ? tokens.indicatorColor.withValues(alpha: 0.08)
            : null,
        border: tokens.indicatorColor,
        borderWidth: tokens.indicatorShape == SmartIndicatorShape.fill
            ? tokens.borderWidth + 0.8
            : 0,
      ),
    );
  }
}
