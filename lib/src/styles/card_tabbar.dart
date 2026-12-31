import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../models/smart_tab_details.dart';
import '../painters/shadow_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import '../utils/smart_tab_colors.dart';
import '../widgets/smart_tab_content.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.card`.
class CardTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const CardTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.spring;

  @override
  bool get hasSurface => false;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) {
    final scheme = input.scheme;
    final custom = input.overrides.indicatorColor != null;
    final solid = custom || input.highContrast;
    return baseTabTheme(input).copyWith(
      backgroundColor: input.dark
          ? scheme.surfaceContainerHigh
          : scheme.surfaceContainerLowest,
      indicatorColor: solid ? input.accent : scheme.primaryContainer,
      selectedColor: solid
          ? input.onAccent
          : legibleOn(scheme.primaryContainer, scheme.onPrimaryContainer),
      height: 108,
      // Room for the shadows.
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
      tabPadding: const EdgeInsets.all(12),
      spacing: 10,
      minTabWidth: 104,
      maxTabWidth: 200,
      iconPosition: SmartTabIconPosition.top,
      iconSize: 24,
      iconSpacing: 8,
      borderRadius: 18,
      elevation: 6,
    );
  }

  @override
  double contentHeight(SmartTabTokens tokens, SmartTabContentSize size) =>
      super.contentHeight(tokens, size) +
      (size.hasSubtitle ? size.labelHeight * 0.95 : 0);

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    final tokens = scene.tokens;
    final radius = Radius.circular(tokens.borderRadius);
    for (final (i, rect) in scene.geometry.rects.indexed) {
      final shape = RRect.fromRectAndRadius(rect, radius);
      final enabled = scene.tabs[i].enabled;
      if (enabled) {
        paintShadows(
          canvas,
          shape,
          shadowsOf(tokens, strength: 0.6 + 0.4 * scene.motion.progressOf(i)),
        );
      }
      canvas.drawRRect(
        shape,
        Paint()
          ..color = enabled
              ? tokens.backgroundColor
              : tokens.backgroundColor.withValues(
                  alpha: tokens.backgroundColor.a * 0.6,
                ),
      );
      if (tokens.borderWidth > 0) {
        canvas.drawRRect(
          shape.deflate(tokens.borderWidth / 2),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = tokens.borderWidth
            ..color = tokens.borderColor.withValues(
              alpha: tokens.borderColor.a * (scene.highContrast ? 1 : 0.6),
            ),
        );
      }
    }
    paintIndicator(canvas, scene, const SmartIndicatorLook());
  }

  @override
  Widget content(SmartTabDetails details, SmartTabScene scene) =>
      SmartTabContent(
        details: details,
        tokens: scene.tokens,
        subtitle: details.tab.subtitle,
      );
}
