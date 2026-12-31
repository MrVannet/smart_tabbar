import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.iconBadge`.
class IconBadgeTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const IconBadgeTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.bounce;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) =>
      baseTabTheme(input).copyWith(
        backgroundColor: input.dark
            ? input.scheme.surfaceContainer
            : input.scheme.surfaceContainerLowest,
        selectedColor: input.accent,
        labelStyle: baseTabTheme(input).labelStyle!.copyWith(fontSize: 12),
        height: 76,
        padding: const EdgeInsets.all(6),
        tabPadding: const EdgeInsets.symmetric(horizontal: 12),
        iconPosition: SmartTabIconPosition.top,
        iconSize: 24,
        iconSpacing: 4,
        borderRadius: 22,
        elevation: 6,
      );

  @override
  Widget surface(SmartTabTokens tokens, SmartTabScene scene, Widget child) =>
      box(tokens, child, bordered: true);

  @override
  void paint(Canvas canvas, SmartTabScene scene) => paintIndicator(
    canvas,
    scene,
    SmartIndicatorLook(
      color: scene.tokens.indicatorShape == SmartIndicatorShape.fill
          ? scene.tokens.indicatorColor.withValues(
              alpha: scene.dark ? 0.18 : 0.1,
            )
          : null,
      border: scene.highContrast ? scene.tokens.indicatorColor : null,
      borderWidth: scene.highContrast ? 2 : 0,
    ),
  );
}
