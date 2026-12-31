import 'package:flutter/widgets.dart';

import '../widgets/smart_tab.dart';

/// The state of a tab, for a [SmartTabBuilder].
@immutable
class SmartTabDetails {
  /// Creates a state.
  const SmartTabDetails({
    required this.index,
    required this.tab,
    required this.progress,
    required this.reached,
    required this.isSelected,
    required this.isHovered,
    required this.isFocused,
    required this.isPressed,
    required this.labelStyle,
    required this.iconColor,
    required this.iconSize,
    required this.textScaler,
  });

  /// The place of the tab, from 0.
  final int index;

  /// The tab.
  final SmartTab tab;

  /// How far the tab is selected, from 0 to 1. It changes during animations and
  /// swipes.
  final double progress;

  /// How far the selection has come to this tab or gone past it, from 0 to 1.
  final double reached;

  /// Whether the tab is selected or about to be.
  final bool isSelected;

  /// Whether a mouse is over the tab.
  final bool isHovered;

  /// Whether the tab has the keyboard focus.
  final bool isFocused;

  /// Whether a finger is on the tab.
  final bool isPressed;

  /// The text style at this moment, with its colour.
  final TextStyle labelStyle;

  /// The icon colour at this moment.
  final Color iconColor;

  /// The size of icons.
  final double iconSize;

  /// The text scale that fits into the bar.
  final TextScaler textScaler;
}

/// The state of the indicator, for a [SmartIndicatorBuilder].
@immutable
class SmartIndicatorDetails {
  /// Creates a state.
  const SmartIndicatorDetails({
    required this.position,
    required this.from,
    required this.to,
  });

  /// Where the indicator is. 1.5 is in the middle between tab 1 and tab 2.
  final double position;

  /// The tab where the current way starts.
  final double from;

  /// The tab where the current way ends.
  final double to;

  /// How much of the way is done, from 0 to 1.
  double get travel =>
      from == to ? 1 : ((position - from) / (to - from)).clamp(0.0, 1.0);
}

/// Builds the content of a tab. [child] is what the style would show.
typedef SmartTabBuilder = Widget Function(
  BuildContext context,
  SmartTabDetails details,
  Widget child,
);

/// Builds an indicator. It gets the size of the area behind the selected tab
/// and moves by itself.
typedef SmartIndicatorBuilder = Widget Function(
  BuildContext context,
  SmartIndicatorDetails details,
);
