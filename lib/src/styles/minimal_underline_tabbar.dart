import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.minimalUnderline`.
class MinimalUnderlineTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const MinimalUnderlineTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.slide;

  @override
  bool get hasSurface => false;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) =>
      baseTabTheme(input).copyWith(
        backgroundColor: const Color(0x00000000),
        selectedColor: input.scheme.onSurface,
        height: 48,
        padding: EdgeInsets.zero,
        tabPadding: const EdgeInsets.symmetric(horizontal: 16),
        borderRadius: 8,
        indicatorShape: SmartIndicatorShape.line,
      );

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    final tokens = scene.tokens;
    final rects = scene.geometry.rects;
    if (rects.isEmpty) return;
    final bar = rects.first.expandToInclude(rects.last);
    canvas.drawRect(bar, Paint()..color = tokens.backgroundColor);
    if (tokens.borderWidth > 0) {
      final top = tokens.indicatorPosition == SmartIndicatorPosition.top;
      canvas.drawRect(
        Rect.fromLTWH(
          bar.left,
          top ? bar.top : bar.bottom - tokens.borderWidth,
          bar.width,
          tokens.borderWidth,
        ),
        Paint()..color = tokens.borderColor,
      );
    }
    paintIndicator(canvas, scene, const SmartIndicatorLook());
  }
}
