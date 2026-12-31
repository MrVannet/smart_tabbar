import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../utils/smart_tab_geometry.dart';

/// Lays out the tabs next to each other and records where they are.
///
/// With an [indicatorRect], the first child is the indicator. It follows
/// [relayout] without a new layout of the tabs.
class SmartTabRow extends MultiChildRenderObjectWidget {
  /// Creates a row.
  const SmartTabRow({
    super.key,
    required this.geometry,
    required this.layout,
    required this.viewport,
    required this.spacing,
    required this.minTabWidth,
    required this.maxTabWidth,
    required this.contentInset,
    required this.textDirection,
    this.tabWidth,
    this.indicatorRect,
    this.relayout,
    super.children,
  });

  /// Where the result goes.
  final SmartTabGeometry geometry;

  /// How the tabs share the width.
  final SmartTabLayout layout;

  /// The visible width. May be infinite.
  final double viewport;

  /// The space between the tabs.
  final double spacing;

  /// The smallest width of a tab.
  final double minTabWidth;

  /// The largest width of a tab.
  final double maxTabWidth;

  /// The part of a tab that is not content, on both sides together.
  final double contentInset;

  /// The reading direction.
  final TextDirection textDirection;

  /// The width of every tab.
  final double? tabWidth;

  /// The area of the indicator, when the first child is one.
  final Rect Function()? indicatorRect;

  /// Moves the indicator when it notifies.
  final Listenable? relayout;

  @override
  RenderSmartTabRow createRenderObject(BuildContext context) =>
      RenderSmartTabRow().._update(this);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSmartTabRow renderObject,
  ) => renderObject._update(this);
}

/// The place of a tab.
class SmartTabRowParentData extends ContainerBoxParentData<RenderBox> {}

/// The render object of [SmartTabRow].
class RenderSmartTabRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, SmartTabRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, SmartTabRowParentData> {
  SmartTabRow? _config;
  Listenable? _relayout;

  void _update(SmartTabRow config) {
    final old = _config;
    _config = config;
    final relayout = config.indicatorRect == null ? null : config.relayout;
    if (!identical(relayout, _relayout)) {
      if (attached) {
        _relayout?.removeListener(markNeedsLayout);
        relayout?.addListener(markNeedsLayout);
      }
      _relayout = relayout;
    }
    if (old == null ||
        old.geometry != config.geometry ||
        old.layout != config.layout ||
        old.viewport != config.viewport ||
        old.spacing != config.spacing ||
        old.minTabWidth != config.minTabWidth ||
        old.maxTabWidth != config.maxTabWidth ||
        old.contentInset != config.contentInset ||
        old.textDirection != config.textDirection ||
        old.tabWidth != config.tabWidth ||
        config.indicatorRect != null ||
        old.indicatorRect != null) {
      markNeedsLayout();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _relayout?.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _relayout?.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! SmartTabRowParentData) {
      child.parentData = SmartTabRowParentData();
    }
  }

  RenderBox? get _indicator =>
      _config!.indicatorRect == null ? null : firstChild;

  List<RenderBox> get _tabs {
    final indicator = _indicator;
    return [
      for (
        var child = indicator == null ? firstChild : childAfter(indicator);
        child != null;
        child = childAfter(child)
      )
        child,
    ];
  }

  (List<double> widths, List<double> contents) _widths(
    List<RenderBox> tabs,
    double height,
  ) {
    final config = _config!;
    if (tabs.isEmpty) return (const [], const []);
    final natural = [
      for (final tab in tabs) tab.getMaxIntrinsicWidth(height).ceilToDouble(),
    ];
    final contents = [
      for (final width in natural) math.max(0.0, width - config.contentInset),
    ];
    if (config.tabWidth case final width?) {
      return (List.filled(tabs.length, width), contents);
    }
    final low = math.min(config.minTabWidth, config.maxTabWidth);
    final wanted = [
      for (final width in natural) width.clamp(low, config.maxTabWidth),
    ];
    if (config.layout == SmartTabLayout.scrollable) return (wanted, contents);
    final widest = wanted.reduce(math.max);
    if (config.viewport.isInfinite) {
      return (List.filled(tabs.length, widest), contents);
    }
    final gaps = config.spacing * (tabs.length - 1);
    final free = math.max(0.0, config.viewport - gaps);
    final share = math.min(free / tabs.length, config.maxTabWidth);
    if (config.layout == SmartTabLayout.fixed || widest <= share) {
      return (List.filled(tabs.length, math.max(share, low)), contents);
    }
    final total = wanted.reduce((a, b) => a + b);
    // Not all are narrow enough for equal widths, but together they fit.
    final extra = total < free ? (free - total) / tabs.length : 0.0;
    return ([for (final width in wanted) width + extra], contents);
  }

  double _height(BoxConstraints constraints) {
    if (constraints.hasTightHeight) return constraints.maxHeight;
    return constraints.constrainHeight(
      computeMaxIntrinsicHeight(double.infinity),
    );
  }

  Size _sizeFor(List<double> widths, double height) => Size(
    widths.fold(0.0, (a, b) => a + b) +
        _config!.spacing * math.max(0, widths.length - 1),
    height,
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _sizeFor(_widths(_tabs, height).$1, 0).width;

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _tabs.fold(
    0,
    (height, tab) =>
        math.max(height, tab.getMaxIntrinsicHeight(double.infinity)),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final height = _height(constraints);
    return constraints.constrain(_sizeFor(_widths(_tabs, height).$1, height));
  }

  @override
  void performLayout() {
    final config = _config!;
    final tabs = _tabs;
    final height = _height(constraints);
    final (widths, contents) = _widths(tabs, height);
    size = constraints.constrain(_sizeFor(widths, height));
    final rtl = config.textDirection == TextDirection.rtl;
    final rects = <Rect>[];
    var x = 0.0;
    for (final (i, tab) in tabs.indexed) {
      tab.layout(BoxConstraints.tightFor(width: widths[i], height: height));
      final left = rtl ? size.width - x - widths[i] : x;
      (tab.parentData! as SmartTabRowParentData).offset = Offset(left, 0);
      rects.add(Rect.fromLTWH(left, 0, widths[i], height));
      x += widths[i] + config.spacing;
    }
    config.geometry
      ..rects = rects
      ..contentWidths = contents;
    if (_indicator case final indicator?) {
      final rect = config.indicatorRect!();
      indicator.layout(
        BoxConstraints.tightFor(
          width: math.max(0, rect.width),
          height: math.max(0, rect.height),
        ),
      );
      (indicator.parentData! as SmartTabRowParentData).offset = rect.topLeft;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
