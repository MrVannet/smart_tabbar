import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import '../utils/smart_tab_colors.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.segmentedButton`.
class SegmentedButtonTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const SegmentedButtonTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.slide;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) {
    final custom = input.overrides.indicatorColor != null;
    final scheme = input.scheme;
    final solid = custom || input.highContrast;
    return baseTabTheme(input).copyWith(
      backgroundColor: scheme.surface,
      indicatorColor: solid ? input.accent : scheme.secondaryContainer,
      selectedColor: solid
          ? input.onAccent
          : legibleOn(scheme.secondaryContainer, scheme.onSecondaryContainer),
      unselectedColor: scheme.onSurface,
      borderColor: scheme.outline,
      separatorColor: scheme.outline,
      height: 48,
      padding: EdgeInsets.zero,
      borderRadius: 24,
    );
  }

  @override
  double indicatorRadius(SmartTabTokens tokens, TextDirection direction) =>
      tokens.data.indicatorRadius ?? 0;

  @override
  Widget surface(SmartTabTokens tokens, SmartTabScene scene, Widget child) =>
      box(tokens, child, bordered: true);

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    paintIndicator(canvas, scene, const SmartIndicatorLook());
    final tokens = scene.tokens;
    if (tokens.separatorWidth <= 0) return;
    final paint = Paint()
      ..color = tokens.separatorColor
      ..strokeWidth = tokens.separatorWidth;
    final rects = scene.geometry.rects;
    for (var i = 1; i < rects.length; i++) {
      final x =
          (scene.rtl
              ? rects[i].right + rects[i - 1].left
              : rects[i].left + rects[i - 1].right) /
          2;
      canvas.drawLine(
        Offset(x, rects[i].top),
        Offset(x, rects[i].bottom),
        paint,
      );
    }
  }
}
