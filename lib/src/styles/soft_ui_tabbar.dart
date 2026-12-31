import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.softUI`.
///
/// The bar is raised from the page and the selected tab is pressed into it. It
/// looks best on a page with the same colour.
class SoftUITabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const SoftUITabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.elastic;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) =>
      baseTabTheme(input).copyWith(
        backgroundColor: input.dark
            ? input.scheme.surfaceContainer
            : Color.alphaBlend(
                input.scheme.primary.withValues(alpha: 0.05),
                const Color(0xFFECEEF4),
              ),
        selectedColor: input.accent,
        indicatorColor: const Color(0x00000000),
        padding: const EdgeInsets.all(6),
        height: 60,
        borderRadius: 22,
        elevation: 8,
      );

  /// A light from the upper left and a shade at the lower right.
  static List<BoxShadow> _pair(
    SmartTabTokens tokens,
    double size, {
    required bool dark,
    bool inner = false,
  }) {
    if (tokens.data.shadows case final shadows? when !inner) return shadows;
    if (size <= 0) return const [];
    final light = BoxShadow(
      color: Color.from(alpha: dark ? 0.06 : 0.95, red: 1, green: 1, blue: 1),
      blurRadius: size * 1.4,
      offset: Offset(size, size) * (inner ? -0.45 : -0.6),
    );
    final shade = BoxShadow(
      color: dark
          ? const Color(0x80000000)
          : const Color(0xFF8A93AD).withValues(alpha: 0.42),
      blurRadius: size * 1.4,
      offset: Offset(size, size) * (inner ? 0.45 : 0.6),
    );
    return [light, shade];
  }

  @override
  Widget surface(SmartTabTokens tokens, SmartTabScene scene, Widget child) =>
      box(
        tokens,
        child,
        bordered: scene.highContrast,
        shadows: _pair(tokens, tokens.elevation, dark: scene.dark),
      );

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    final tokens = scene.tokens;
    paintIndicator(
      canvas,
      scene,
      SmartIndicatorLook(
        innerShadows: _pair(
          tokens,
          tokens.elevation * 0.7,
          dark: scene.dark,
          inner: true,
        ),
        border: scene.highContrast ? tokens.selectedColor : null,
        borderWidth: scene.highContrast ? 2 : 0,
      ),
    );
  }
}
