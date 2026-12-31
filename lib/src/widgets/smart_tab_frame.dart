import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Takes the full width and up to [height], whatever its child does.
///
/// Because the size does not depend on the child, a new layout inside of the
/// bar never reaches the page. Without a limit for the width, the bar is as
/// wide as its child.
class SmartTabFrame extends SingleChildRenderObjectWidget {
  /// Creates a frame.
  const SmartTabFrame({super.key, required this.height, super.child});

  /// The wanted height.
  final double height;

  @override
  RenderSmartTabFrame createRenderObject(BuildContext context) =>
      RenderSmartTabFrame(height);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSmartTabFrame renderObject,
  ) => renderObject.height = height;
}

/// The render object of [SmartTabFrame].
class RenderSmartTabFrame extends RenderProxyBox {
  /// Creates a render object.
  RenderSmartTabFrame(this._height);

  double _height;

  /// The wanted height.
  double get height => _height;
  set height(double value) {
    if (_height == value) return;
    _height = value;
    markNeedsLayout();
  }

  double _heightIn(BoxConstraints constraints) =>
      math.min(_height, constraints.maxHeight);

  // The child cannot tell its width before its layout.
  @override
  double computeMinIntrinsicWidth(double height) => 0;

  @override
  double computeMaxIntrinsicWidth(double height) => 0;

  @override
  double computeMinIntrinsicHeight(double width) => _height;

  @override
  double computeMaxIntrinsicHeight(double width) => _height;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    if (constraints.hasBoundedWidth) {
      return constraints.constrain(
        Size(constraints.maxWidth, _heightIn(constraints)),
      );
    }
    assert(
      debugCannotComputeDryLayout(
        reason: 'The width of the tabs is only known after their layout.',
      ),
    );
    return Size.zero;
  }

  @override
  void performLayout() {
    final height = _heightIn(constraints);
    if (constraints.hasBoundedWidth) {
      size = constraints.constrain(Size(constraints.maxWidth, height));
      child!.layout(BoxConstraints.tight(Size(size.width, height)));
    } else {
      child!.layout(
        BoxConstraints(minHeight: height, maxHeight: height),
        parentUsesSize: true,
      );
      size = constraints.constrain(child!.size);
    }
  }
}
