import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../animations/smart_tab_engine.dart';
import '../controllers/smart_tab_motion_controller.dart';
import '../enums/smart_tab_enums.dart';
import '../models/smart_glass_config.dart';
import '../models/smart_tab_details.dart';
import '../painters/shadow_painter.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import '../utils/smart_tab_colors.dart';
import '../utils/smart_tab_geometry.dart';
import '../widgets/smart_tab.dart';
import '../widgets/smart_tab_content.dart';

/// What a style needs to choose its values.
class SmartTabStyleInput {
  /// Creates an input.
  const SmartTabStyleInput({
    required this.scheme,
    required this.textStyle,
    required this.overrides,
    required this.highContrast,
  });

  /// The colours of the app.
  final ColorScheme scheme;

  /// The text style of the app for labels.
  final TextStyle textStyle;

  /// What the developer set. Other values may depend on it.
  final SmartTabThemeData overrides;

  /// Whether the user asked for more contrast.
  final bool highContrast;

  /// Whether the theme is dark.
  bool get dark => scheme.brightness == Brightness.dark;

  /// The colour of a solid indicator.
  Color get accent => overrides.indicatorColor ?? scheme.primary;

  /// The colour of content on [accent].
  Color get onAccent => overrides.indicatorColor == null
      ? scheme.onPrimary
      : readableOn(overrides.indicatorColor!);
}

/// What the content of the tabs consists of.
class SmartTabContentSize {
  /// Describes the content of [tabs].
  SmartTabContentSize(List<SmartTab> tabs, this.labelHeight)
    : hasLabel = tabs.any((tab) => tab.label != null),
      hasSubtitle = tabs.any((tab) => tab.subtitle != null),
      inlineBadgeLength = tabs.fold(
        0,
        (length, tab) => tab.label == null
            ? length
            : math.max(length, tab.badgeText?.length ?? 0),
      ),
      hasIcon = tabs.any(
        (tab) => tab.icon != null || tab.leading != null || tab.image != null,
      );

  /// The height of one line of text.
  final double labelHeight;

  /// Whether any tab has a label.
  final bool hasLabel;

  /// Whether any tab has a second line.
  final bool hasSubtitle;

  /// The length of the longest badge text next to a label.
  final int inlineBadgeLength;

  /// Whether any tab has something in the place of the icon.
  final bool hasIcon;
}

/// Everything that a style paints with, at one moment.
class SmartTabScene {
  /// Creates a scene.
  const SmartTabScene({
    required this.tabs,
    required this.tokens,
    required this.geometry,
    required this.motion,
    required this.engine,
    required this.dark,
    required this.rtl,
    required this.highContrast,
    required this.contentTop,
    required this.showProgress,
    required this.showIndicator,
    required this.indicatorRadius,
  });

  /// The tabs.
  final List<SmartTab> tabs;

  /// The look.
  final SmartTabTokens tokens;

  /// Where the tabs are.
  final SmartTabGeometry geometry;

  /// Where the selection is.
  final SmartTabMotionController motion;

  /// The rules of the movement.
  final SmartTabEngine engine;

  /// Whether the theme is dark.
  final bool dark;

  /// Whether the reading direction is right to left.
  final bool rtl;

  /// Whether the user asked for more contrast.
  final bool highContrast;

  /// The space above the content, for styles that paint next to it.
  final double contentTop;

  /// Whether steps before the selected one count as done.
  final bool showProgress;

  /// Whether the style paints the indicator.
  final bool showIndicator;

  /// The corners of the indicator.
  final double indicatorRadius;

  /// The indicator at this moment, if it had to cover [rects].
  SmartIndicatorFrame frame(List<Rect> rects) => engine.frame(
    rects,
    position: motion.position,
    from: motion.from,
    to: motion.to,
  );

  /// How far the selection has come to the tab at [index] or gone past it.
  double reached(int index) => showProgress
      ? (motion.position - index + 1).clamp(0.0, 1.0)
      : motion.progressOf(index);
}

/// What makes one style different from the others.
abstract class SmartTabStyleDelegate {
  /// Creates a style.
  const SmartTabStyleDelegate();

  /// The animation when the developer chose none.
  SmartTabAnimation get animation => SmartTabAnimation.slide;

  /// The layout when the developer chose none.
  SmartTabLayout get layout => SmartTabLayout.auto;

  /// Whether the tabs are on one common surface. If not, they scroll to the
  /// edge of the bar.
  bool get hasSurface => true;

  /// The values of this style.
  SmartTabThemeData defaults(SmartTabStyleInput input);

  /// The height that the content of a tab needs.
  double contentHeight(SmartTabTokens tokens, SmartTabContentSize size) {
    final label = size.hasLabel ? size.labelHeight : 0.0;
    final icon = size.hasIcon ? tokens.iconSize : 0.0;
    return tokens.iconPosition == SmartTabIconPosition.top
        ? icon + label + (icon > 0 && label > 0 ? tokens.iconSpacing : 0)
        : math.max(icon, label);
  }

  /// The width of the parts of the content that cannot get smaller.
  double minContentWidth(SmartTabTokens tokens, SmartTabContentSize size) {
    final icon = size.hasIcon ? tokens.iconSize : 0.0;
    if (tokens.iconPosition == SmartTabIconPosition.top) return icon;
    final letters = size.inlineBadgeLength;
    final badge = letters == 0
        ? 0.0
        : 6 + tokens.badgeSize * math.max(1, 0.52 + 0.46 * letters);
    return icon + (size.hasLabel ? tokens.iconSpacing : 0) + badge;
  }

  /// The corners of the indicator.
  double indicatorRadius(SmartTabTokens tokens, TextDirection direction) =>
      tokens.data.indicatorRadius ??
      (hasSurface
          ? math.max(
              0,
              tokens.borderRadius - tokens.padding.resolve(direction).top,
            )
          : tokens.borderRadius);

  /// Puts [child] on the surface of the bar.
  Widget surface(SmartTabTokens tokens, SmartTabScene scene, Widget child) =>
      child;

  /// Paints what is behind the content of the tabs.
  void paint(Canvas canvas, SmartTabScene scene);

  /// Builds the content of a tab.
  Widget content(SmartTabDetails details, SmartTabScene scene) =>
      SmartTabContent(details: details, tokens: scene.tokens);

  /// A rounded surface with a shadow and, if [bordered], an outline.
  @protected
  Widget box(
    SmartTabTokens tokens,
    Widget child, {
    bool bordered = false,
    List<BoxShadow>? shadows,
  }) {
    final radius = BorderRadius.circular(tokens.borderRadius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.backgroundColor,
        borderRadius: radius,
        boxShadow: shadows ?? shadowsOf(tokens),
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: bordered && tokens.borderWidth > 0
              ? Border.all(color: tokens.borderColor, width: tokens.borderWidth)
              : null,
        ),
        child: ClipRRect(borderRadius: radius, child: child),
      ),
    );
  }
}

/// The values that most styles share.
SmartTabThemeData baseTabTheme(SmartTabStyleInput input) {
  final scheme = input.scheme;
  final contrast = input.highContrast;
  return SmartTabThemeData(
    backgroundColor: scheme.surfaceContainerHigh,
    selectedColor: input.onAccent,
    unselectedColor: contrast ? scheme.onSurface : scheme.onSurfaceVariant,
    disabledColor: scheme.onSurface.withValues(alpha: 0.38),
    indicatorColor: input.accent,
    borderColor: contrast ? scheme.onSurface : scheme.outlineVariant,
    shadowColor: scheme.shadow,
    focusColor: scheme.onSurface,
    separatorColor: contrast ? scheme.onSurface : scheme.outlineVariant,
    lineColor: contrast ? scheme.outline : scheme.outlineVariant,
    badgeColor: scheme.error,
    badgeTextColor: input.overrides.badgeColor == null
        ? scheme.onError
        : readableOn(input.overrides.badgeColor!),
    gradientColors: const [
      Color(0xFF4F46E5),
      Color(0xFF7C3AED),
      Color(0xFFDB2777),
    ],
    labelStyle: input.textStyle.copyWith(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      decoration: TextDecoration.none,
    ),
    iconSize: 20,
    height: 56,
    minTabWidth: 48,
    maxTabWidth: 240,
    padding: const EdgeInsets.all(4),
    tabPadding: const EdgeInsets.symmetric(horizontal: 14),
    spacing: 0,
    iconSpacing: 8,
    iconPosition: SmartTabIconPosition.start,
    borderRadius: 28,
    borderWidth: 1,
    elevation: 0,
    indicatorShape: SmartIndicatorShape.fill,
    indicatorPosition: SmartIndicatorPosition.bottom,
    indicatorThickness: 3,
    indicatorPadding: EdgeInsets.zero,
    glass: const SmartGlassConfig(),
    badgeSize: 18,
    avatarSize: 48,
    avatarShape: SmartAvatarShape.circle,
    ringWidth: 2.5,
    separatorWidth: 1,
    lineThickness: 3,
    nodeSize: 36,
  );
}
