import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.floatingPill`.
class FloatingPillTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const FloatingPillTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.spring;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) =>
      baseTabTheme(input).copyWith(
        backgroundColor: input.dark
            ? input.scheme.surfaceContainerHigh
            : input.scheme.surfaceContainerLowest,
        elevation: 10,
      );

  @override
  Widget surface(SmartTabTokens tokens, SmartTabScene scene, Widget child) =>
      box(tokens, child, bordered: scene.highContrast);

  @override
  void paint(Canvas canvas, SmartTabScene scene) =>
      paintIndicator(canvas, scene, const SmartIndicatorLook());
}
