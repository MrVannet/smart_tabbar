import 'dart:ui';

/// Where the tabs are. The layout writes it and the painters read it.
class SmartTabGeometry {
  /// The area of each tab, by index.
  List<Rect> rects = const [];

  /// The width of the content of each tab, by index.
  List<double> contentWidths = const [];

  /// The area as wide as the content, in the middle of each tab.
  List<Rect> get contentRects => [
    for (final (i, rect) in rects.indexed)
      Rect.fromCenter(
        center: rect.center,
        width: contentWidths[i].clamp(0, rect.width),
        height: rect.height,
      ),
  ];

  /// The area at [position], which may be between two tabs.
  ///
  /// Beyond the first and the last tab, the area gets narrower at the outer
  /// edge, as if it was pressed against a wall.
  static Rect rectAt(List<Rect> rects, double position) {
    if (rects.isEmpty) return Rect.zero;
    final last = rects.length - 1;
    if (position < 0 || position > last) {
      final first = position < 0;
      final edge = first ? rects.first : rects.last;
      final inner = last == 0 ? edge : rects[first ? 1 : last - 1];
      final over = position < 0 ? -position : position - last;
      final press = edge.width * (over * 0.5).clamp(0.0, 0.4);
      return inner.center.dx > edge.center.dx
          ? Rect.fromLTRB(edge.left, edge.top, edge.right - press, edge.bottom)
          : Rect.fromLTRB(edge.left + press, edge.top, edge.right, edge.bottom);
    }
    final index = position.floor();
    if (index == last) return rects[last];
    return Rect.lerp(rects[index], rects[index + 1], position - index)!;
  }
}
