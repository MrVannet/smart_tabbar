import 'package:flutter/widgets.dart';

import '../themes/smart_tab_tokens.dart';
import '../utils/smart_tab_colors.dart';
import 'smart_tab.dart';

/// The badge of a tab: a number, a short text or a dot.
class SmartTabBadge extends StatelessWidget {
  /// Creates a badge for [tab].
  const SmartTabBadge({super.key, required this.tab, required this.tokens});

  /// The tab.
  final SmartTab tab;

  /// The look.
  final SmartTabTokens tokens;

  @override
  Widget build(BuildContext context) {
    final text = tab.badgeText;
    final color = tab.badgeColor ?? tokens.badgeColor;
    final size = tokens.badgeSize;
    final still = MediaQuery.disableAnimationsOf(context);
    final Widget badge;
    if (text != null) {
      badge = Container(
        key: ValueKey(text),
        height: size,
        constraints: BoxConstraints(minWidth: size),
        padding: EdgeInsets.symmetric(horizontal: size * 0.26),
        decoration: ShapeDecoration(color: color, shape: const StadiumBorder()),
        child: Center(
          widthFactor: 1,
          child: Text(
            text,
            maxLines: 1,
            // The badge has a fixed size, so its text does not grow.
            textScaler: TextScaler.noScaling,
            style: tokens.labelStyle.copyWith(
              color: tab.badgeColor == null
                  ? tokens.badgeTextColor
                  : readableOn(color),
              fontSize: size * 0.61,
              fontWeight: FontWeight.w700,
              height: 1.1,
            ),
          ),
        ),
      );
    } else {
      badge = Container(
        key: const ValueKey('dot'),
        width: size / 2,
        height: size / 2,
        decoration: ShapeDecoration(color: color, shape: const CircleBorder()),
      );
    }
    return AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutBack,
      transitionBuilder: (child, animation) =>
          ScaleTransition(scale: animation, child: child),
      child: badge,
    );
  }
}

/// Puts the badge of [tab] on the upper corner of [child], if it has one.
class SmartTabWithBadge extends StatelessWidget {
  /// Creates a widget with a badge.
  const SmartTabWithBadge({
    super.key,
    required this.tab,
    required this.tokens,
    required this.size,
    required this.child,
  });

  /// The tab.
  final SmartTab tab;

  /// The look.
  final SmartTabTokens tokens;

  /// The width of [child].
  final double size;

  /// What the badge is on.
  final Widget child;

  @override
  Widget build(BuildContext context) => !tab.hasBadge
      ? child
      : Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            // Fixed at its start, so that long texts grow away from the icon.
            PositionedDirectional(
              top: tab.badgeText == null ? 0 : -tokens.badgeSize * 0.22,
              start: size * (tab.badgeText == null ? 0.7 : 0.58),
              child: SmartTabBadge(tab: tab, tokens: tokens),
            ),
          ],
        );
}
