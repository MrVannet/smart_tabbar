import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../models/smart_tab_details.dart';
import '../themes/smart_tab_tokens.dart';
import 'smart_tab.dart';
import 'smart_tab_avatar.dart';
import 'smart_tab_badge.dart';

export 'smart_tab_badge.dart' show SmartTabWithBadge;

/// The label of a tab, on one line.
class SmartTabLabel extends StatelessWidget {
  /// Creates a label.
  const SmartTabLabel(
    this.text, {
    super.key,
    required this.details,
    this.style,
  });

  /// The text.
  final String text;

  /// The state of the tab.
  final SmartTabDetails details;

  /// The style. Defaults to the one of [details].
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    softWrap: false,
    overflow: TextOverflow.ellipsis,
    textAlign: TextAlign.center,
    textScaler: details.textScaler,
    style: style ?? details.labelStyle,
  );
}

/// What is in the place of the icon: a widget, a picture or an icon.
class SmartTabSymbol extends StatelessWidget {
  /// Creates a symbol.
  const SmartTabSymbol({
    super.key,
    required this.details,
    required this.size,
    required this.color,
  });

  /// The state of the tab.
  final SmartTabDetails details;

  /// The width and the height.
  final double size;

  /// The colour of icons.
  final Color color;

  /// Whether [tab] has a symbol.
  static bool has(SmartTab tab) =>
      tab.icon != null || tab.leading != null || tab.image != null;

  @override
  Widget build(BuildContext context) {
    final tab = details.tab;
    if (tab.leading case final leading?) {
      return IconTheme.merge(
        data: IconThemeData(size: size, color: color),
        child: SizedBox.square(
          dimension: size,
          child: Center(child: leading),
        ),
      );
    }
    if (tab.image != null) {
      return Opacity(
        opacity: tab.enabled ? 1 : 0.45,
        child: ClipOval(
          child: SmartTabPicture(
            tab: tab,
            size: size,
            color: color,
            style: details.labelStyle,
          ),
        ),
      );
    }
    final icon = details.progress > 0.5
        ? tab.selectedIcon ?? tab.icon
        : tab.icon;
    return Icon(icon, size: size, color: color);
  }
}

/// The usual content: icon, label and badge.
class SmartTabContent extends StatelessWidget {
  /// Creates a content.
  const SmartTabContent({
    super.key,
    required this.details,
    required this.tokens,
    this.subtitle,
  });

  /// The state of the tab.
  final SmartTabDetails details;

  /// The look.
  final SmartTabTokens tokens;

  /// A second line below the label.
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final tab = details.tab;
    final top = tokens.iconPosition == SmartTabIconPosition.top;
    final hasSymbol = SmartTabSymbol.has(tab);
    final label = tab.label;
    // Next to a label, a number on the icon would cover the text.
    final onSymbol =
        hasSymbol && (top || label == null || tab.badgeText == null);
    Widget? symbol;
    if (hasSymbol) {
      symbol = SmartTabSymbol(
        details: details,
        size: tokens.iconSize,
        color: details.iconColor,
      );
      if (onSymbol) {
        symbol = SmartTabWithBadge(
          tab: tab,
          tokens: tokens,
          size: tokens.iconSize,
          child: symbol,
        );
      }
    }
    final inlineBadge = tab.hasBadge && !onSymbol
        ? Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: SmartTabBadge(tab: tab, tokens: tokens),
          )
        : null;
    Widget? text;
    if (label != null) {
      text = SmartTabLabel(label, details: details);
      if (subtitle case final subtitle?) {
        final style = details.labelStyle;
        text = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: text),
            Flexible(
              child: SmartTabLabel(
                subtitle,
                details: details,
                style: style.copyWith(
                  fontSize: (style.fontSize ?? 14) * 0.86,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        );
      }
    }
    if (top) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ?symbol,
            if (symbol != null && text != null)
              SizedBox(height: tokens.iconSpacing),
            if (text != null)
              Flexible(
                child: inlineBadge == null
                    ? text
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(child: text),
                          inlineBadge,
                        ],
                      ),
              ),
          ],
        ),
      );
    }
    final gap = symbol != null && text != null
        ? SizedBox(width: tokens.iconSpacing)
        : null;
    final end = tokens.iconPosition == SmartTabIconPosition.end;
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!end) ...[?symbol, ?gap],
          if (text != null) Flexible(child: text),
          ?inlineBadge,
          if (end) ...[?gap, ?symbol],
        ],
      ),
    );
  }
}
