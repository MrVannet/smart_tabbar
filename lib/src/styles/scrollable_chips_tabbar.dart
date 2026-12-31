import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.scrollableChips`.
class ScrollableChipsTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const ScrollableChipsTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.slide;

  @override
  SmartTabLayout get layout => SmartTabLayout.scrollable;

  @override
  bool get hasSurface => false;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) =>
      baseTabTheme(input).copyWith(
        height: 48,
        padding: EdgeInsets.zero,
        tabPadding: const EdgeInsets.symmetric(horizontal: 16),
        // The chips look 40 high, but react to touches on all 48.
        indicatorPadding: const EdgeInsets.symmetric(vertical: 4),
        spacing: 8,
        iconSize: 18,
        iconSpacing: 6,
        borderRadius: 20,
        borderWidth: input.highContrast ? 1 : 0,
      );

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    final tokens = scene.tokens;
    final inset = tokens.indicatorPadding.resolve(
      scene.rtl ? TextDirection.rtl : TextDirection.ltr,
    );
    final fill = Paint()..color = tokens.backgroundColor;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = tokens.borderWidth
      ..color = tokens.borderColor;
    for (final rect in scene.geometry.rects) {
      final chip = inset.deflateRect(rect);
      final shape = RRect.fromRectAndRadius(
        chip,
        Radius.circular(math.min(tokens.borderRadius, chip.shortestSide / 2)),
      );
      canvas.drawRRect(shape, fill);
      if (tokens.borderWidth > 0) {
        canvas.drawRRect(shape.deflate(tokens.borderWidth / 2), line);
      }
    }
    paintIndicator(canvas, scene, const SmartIndicatorLook());
  }
}
