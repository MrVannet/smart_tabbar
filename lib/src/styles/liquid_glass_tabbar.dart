import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../painters/shadow_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import '../widgets/glass_surface.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.liquidGlass`.
class LiquidGlassTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const LiquidGlassTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.liquidMorph;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) {
    final dark = input.dark;
    final front = dark ? const Color(0xFFFFFFFF) : const Color(0xFF101014);
    final back = dark ? const Color(0xFF101014) : const Color(0xFFFFFFFF);
    final contrast = input.highContrast;
    return baseTabTheme(input).copyWith(
      // Over photos and colours, grey labels are hard to read.
      backgroundColor: input.overrides.glass?.tint ?? back,
      selectedColor: contrast ? back : front,
      unselectedColor: contrast ? front : front.withValues(alpha: 0.82),
      indicatorColor: contrast
          ? front
          : const Color(0xFFFFFFFF).withValues(alpha: dark ? 0.2 : 0.62),
      focusColor: front,
      elevation: 12,
    );
  }

  @override
  Widget surface(SmartTabTokens tokens, SmartTabScene scene, Widget child) =>
      GlassSurface(
        config: tokens.glass,
        tint: tokens.backgroundColor,
        radius: tokens.borderRadius,
        shadows: shadowsOf(tokens),
        dark: scene.dark,
        solid: scene.highContrast,
        child: child,
      );

  @override
  void paint(Canvas canvas, SmartTabScene scene) => paintIndicator(
    canvas,
    scene,
    SmartIndicatorLook(
      glass: true,
      shadows: scene.highContrast
          ? const []
          : const [
              BoxShadow(
                color: Color(0x1F000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
    ),
  );
}
