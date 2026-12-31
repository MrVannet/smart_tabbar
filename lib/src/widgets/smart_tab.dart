import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';

/// One tab of a `SmartTabBar`.
///
/// This is a description and not a widget. A tab needs at least one of [label],
/// [icon], [leading], [image] and [child].
@immutable
class SmartTab {
  /// Creates a tab.
  const SmartTab({
    this.label,
    this.subtitle,
    this.icon,
    this.selectedIcon,
    this.leading,
    this.image,
    this.child,
    this.badgeCount,
    this.badgeLabel,
    this.showDot = false,
    this.badgeColor,
    this.enabled = true,
    this.progress,
    this.semanticLabel,
  }) : assert(
         label != null ||
             icon != null ||
             leading != null ||
             image != null ||
             child != null,
         'A tab needs a label, an icon, a leading widget, an image or a child.',
       ),
       assert(
         badgeCount == null || badgeCount >= 0,
         'badgeCount must not be negative',
       );

  /// The text.
  final String? label;

  /// A second, smaller line. Only `SmartTabStyle.card` shows it.
  final String? subtitle;

  /// The icon.
  final IconData? icon;

  /// The icon while the tab is selected. Defaults to [icon].
  final IconData? selectedIcon;

  /// A widget in the place of the icon.
  final Widget? leading;

  /// A picture, such as a [NetworkImage] or an [AssetImage].
  ///
  /// `SmartTabStyle.avatar` shows it large, the other styles in the size of an
  /// icon. While it loads and when it fails, the [icon] or the first letters of
  /// the [label] show instead.
  final ImageProvider? image;

  /// Replaces the whole content of the tab. Give a [semanticLabel], too, when
  /// it contains no text.
  final Widget? child;

  /// A number on the tab. 0 shows no badge, and more than 99 shows "99+".
  final int? badgeCount;

  /// A short text on the tab, such as "New". Used instead of [badgeCount].
  final String? badgeLabel;

  /// Whether a dot shows when there is no other badge.
  final bool showDot;

  /// The colour of the badge of this tab.
  final Color? badgeColor;

  /// Whether the tab can be selected.
  final bool enabled;

  /// The state of this step in `SmartTabStyle.connected`. Without it, the state
  /// follows from the selected tab.
  final SmartTabProgress? progress;

  /// What screen readers say. Defaults to the [label], the [subtitle] and the
  /// text of the badge.
  final String? semanticLabel;

  /// The text on the badge, or null when there is none.
  String? get badgeText => switch ((badgeLabel, badgeCount)) {
    (final label?, _) => label,
    (_, null || 0) => null,
    (_, final count?) => count > 99 ? '99+' : '$count',
  };

  /// Whether the tab has a badge or a dot.
  bool get hasBadge => badgeText != null || showDot;

  /// What screen readers say.
  String? get effectiveSemanticLabel {
    if (semanticLabel != null) return semanticLabel;
    final parts = [?label, ?subtitle, ?badgeText];
    return parts.isEmpty ? null : parts.join(', ');
  }

  /// A copy with other values.
  SmartTab copyWith({
    String? label,
    String? subtitle,
    IconData? icon,
    IconData? selectedIcon,
    Widget? leading,
    ImageProvider? image,
    Widget? child,
    int? badgeCount,
    String? badgeLabel,
    bool? showDot,
    Color? badgeColor,
    bool? enabled,
    SmartTabProgress? progress,
    String? semanticLabel,
  }) => SmartTab(
    label: label ?? this.label,
    subtitle: subtitle ?? this.subtitle,
    icon: icon ?? this.icon,
    selectedIcon: selectedIcon ?? this.selectedIcon,
    leading: leading ?? this.leading,
    image: image ?? this.image,
    child: child ?? this.child,
    badgeCount: badgeCount ?? this.badgeCount,
    badgeLabel: badgeLabel ?? this.badgeLabel,
    showDot: showDot ?? this.showDot,
    badgeColor: badgeColor ?? this.badgeColor,
    enabled: enabled ?? this.enabled,
    progress: progress ?? this.progress,
    semanticLabel: semanticLabel ?? this.semanticLabel,
  );
}
