/// The look of a tab bar.
enum SmartTabStyle {
  /// Blurred, translucent glass with a fluid indicator.
  liquidGlass,

  /// A rounded, floating container with a sliding capsule.
  floatingPill,

  /// Tonal shapes that morph, coloured by the Material 3 scheme.
  materialExpressive,

  /// Plain text with an animated line.
  minimalUnderline,

  /// An indicator filled with a gradient.
  gradient,

  /// Outlined tabs. The outline of the selected one moves.
  outlined,

  /// Soft, neumorphic surfaces with light and dark shadows.
  softUI,

  /// Separate chips that scroll sideways.
  scrollableChips,

  /// Icons above labels, made for counters and status dots.
  iconBadge,

  /// Buttons joined to one, with separators.
  segmentedButton,

  /// Round pictures with an animated ring.
  avatar,

  /// A raised card for each tab.
  card,

  /// Nodes joined by a line, for steps and timelines.
  connected,
}

/// How the selection moves from one tab to another.
enum SmartTabAnimation {
  /// Jumps without movement.
  none,

  /// Slides along a curve.
  slide,

  /// Slides on a spring and swings a little past the tab.
  spring,

  /// Stretches while it moves.
  elastic,

  /// Flows like a drop: the front runs ahead and the middle gets thin.
  liquidMorph,

  /// Shrinks on the old tab and grows on the new one.
  scale,

  /// Fades out on the old tab and in on the new one.
  fade,

  /// Bounces when it arrives. The icon hops.
  bounce,

  /// Slides, and a ring spreads from the new tab.
  ripple,

  /// Snaps to tabs, which lean towards the indicator.
  magnetic,

  /// Slides while its gradient changes colour.
  gradient,

  /// Slides with light around it.
  glow,

  /// Slides, then a reflection runs over it.
  shimmer,

  /// Slides with soft edges that get sharp when it arrives.
  blur,
}

/// How the tabs share the width.
enum SmartTabLayout {
  /// Equal widths when every tab fits, otherwise the tabs scroll.
  auto,

  /// Equal widths. Long labels end with an ellipsis. The bar only scrolls when
  /// not even the icons fit.
  fixed,

  /// Each tab is as wide as its content. The bar scrolls when needed.
  scrollable,
}

/// Where the icon is.
enum SmartTabIconPosition {
  /// Before the label, in reading direction.
  start,

  /// After the label, in reading direction.
  end,

  /// Above the label.
  top,
}

/// The shape of the indicator.
enum SmartIndicatorShape {
  /// A rounded area behind the tab.
  fill,

  /// A line at the edge of the tab.
  line,

  /// A dot at the edge of the tab.
  dot,

  /// No indicator.
  none,
}

/// The edge that a line or a dot sits on.
enum SmartIndicatorPosition {
  /// The upper edge.
  top,

  /// The lower edge.
  bottom,
}

/// The shape of a picture.
enum SmartAvatarShape {
  /// A circle.
  circle,

  /// A square with round corners.
  rounded,

  /// A square.
  square,
}

/// The state of a step in [SmartTabStyle.connected].
enum SmartTabProgress {
  /// Not reached.
  pending,

  /// Done. Shows a check mark.
  completed,

  /// Failed. Shows a cross in the error colour.
  error,
}

/// How much work the glass may cause.
enum SmartGlassQuality {
  /// Blurs, and stops when the device draws too slowly.
  auto,

  /// Always blurs.
  high,

  /// Never blurs. The glass is nearly solid instead.
  low,
}
