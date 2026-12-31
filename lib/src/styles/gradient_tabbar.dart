import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.gradient`.
class GradientTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const GradientTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.gradient;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) =>
      baseTabTheme(input).copyWith(
        backgroundColor: input.scheme.surfaceContainerHigh,
        selectedColor: const Color(0xFFFFFFFF),
        borderRadius: 18,
      );

  @override
  Widget surface(SmartTabTokens tokens, SmartTabScene scene, Widget child) =>
      box(tokens, child, bordered: scene.highContrast);

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    final colors = scene.tokens.gradientColors;
    paintIndicator(
      canvas,
      scene,
      SmartIndicatorLook(
        gradient: colors,
        shadows: [
          BoxShadow(
            color: colors[colors.length ~/ 2].withValues(alpha: 0.35),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
    );
  }
}
