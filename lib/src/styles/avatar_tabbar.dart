import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../models/smart_tab_details.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import '../utils/smart_tab_colors.dart';
import '../widgets/smart_tab_avatar.dart';
import '../widgets/smart_tab_content.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.avatar`.
///
/// Each picture draws its own ring. The indicator is a soft glow behind them.
class AvatarTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const AvatarTabStyle();

  @override
  SmartTabAnimation get animation => SmartTabAnimation.scale;

  @override
  SmartTabLayout get layout => SmartTabLayout.scrollable;

  @override
  bool get hasSurface => false;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) {
    final onPicture = legibleOn(
      input.scheme.secondaryContainer,
      input.scheme.onSecondaryContainer,
    );
    return baseTabTheme(input).copyWith(
      backgroundColor: input.scheme.secondaryContainer,
      selectedColor: input.accent,
      selectedIconColor: onPicture,
      unselectedIconColor: onPicture,
      gradientColors: input.overrides.indicatorColor == null
          ? null
          : [input.accent, input.accent],
      labelStyle: baseTabTheme(input).labelStyle!.copyWith(fontSize: 12),
      height: 100,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      tabPadding: const EdgeInsets.symmetric(horizontal: 6),
      spacing: 4,
      minTabWidth: 76,
      maxTabWidth: 104,
      iconSize: 24,
      iconSpacing: 4,
      borderRadius: 16,
    );
  }

  @override
  double contentHeight(SmartTabTokens tokens, SmartTabContentSize size) =>
      SmartTabAvatar.outerSize(tokens) +
      (size.hasLabel ? tokens.iconSpacing + size.labelHeight : 0);

  @override
  double minContentWidth(SmartTabTokens tokens, SmartTabContentSize size) =>
      SmartTabAvatar.outerSize(tokens);

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    final tokens = scene.tokens;
    final outer = SmartTabAvatar.outerSize(tokens);
    final fill = tokens.indicatorShape == SmartIndicatorShape.fill;
    paintIndicator(
      canvas,
      scene,
      SmartIndicatorLook(
        color: fill ? tokens.indicatorColor.withValues(alpha: 0.16) : null,
        radius: switch (tokens.avatarShape) {
          SmartAvatarShape.circle => outer,
          SmartAvatarShape.rounded => outer * 0.3 + 3,
          SmartAvatarShape.square => 0,
        },
      ),
      areas: [
        for (final rect in scene.geometry.rects)
          Rect.fromCenter(
            center: Offset(rect.center.dx, scene.contentTop + outer / 2),
            width: math.min(rect.width, outer + 6),
            height: outer + 6,
          ),
      ],
    );
  }

  @override
  Widget content(SmartTabDetails details, SmartTabScene scene) => Padding(
    padding: EdgeInsets.only(top: scene.contentTop),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SmartTabWithBadge(
          tab: details.tab,
          tokens: scene.tokens,
          size: SmartTabAvatar.outerSize(scene.tokens),
          child: SmartTabAvatar(details: details, tokens: scene.tokens),
        ),
        if (details.tab.label case final label?) ...[
          SizedBox(height: scene.tokens.iconSpacing),
          Flexible(child: SmartTabLabel(label, details: details)),
        ],
      ],
    ),
  );
}
