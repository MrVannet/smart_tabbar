import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../painters/glass_painter.dart';
import '../painters/shadow_painter.dart';
import '../styles/smart_tab_style_delegate.dart';

/// How a style wants its indicator to look.
@immutable
class SmartIndicatorLook {
  /// Creates a look.
  const SmartIndicatorLook({
    this.color,
    this.gradient,
    this.border,
    this.borderWidth = 0,
    this.shadows = const [],
    this.innerShadows = const [],
    this.glass = false,
    this.radius,
  });

  /// The fill. Defaults to the indicator colour of the theme.
  final Color? color;

  /// The colours of a gradient over the whole bar, instead of [color].
  final List<Color>? gradient;

  /// The colour of an outline.
  final Color? border;

  /// The width of the outline.
  final double borderWidth;

  /// Shadows around it.
  final List<BoxShadow> shadows;

  /// Shadows inside of it.
  final List<BoxShadow> innerShadows;

  /// Whether it reflects light like glass.
  final bool glass;

  /// The corners, when they differ from the ones of the scene.
  final double? radius;
}

/// Paints the indicator of [scene] with the effects of its animation.
///
/// [areas] are the places it can be in. They default to the tabs.
void paintIndicator(
  Canvas canvas,
  SmartTabScene scene,
  SmartIndicatorLook look, {
  List<Rect>? areas,
}) {
  final tokens = scene.tokens;
  final shape = tokens.indicatorShape;
  if (!scene.showIndicator ||
      shape == SmartIndicatorShape.none ||
      scene.geometry.rects.isEmpty) {
    return;
  }
  final direction = scene.rtl ? TextDirection.rtl : TextDirection.ltr;
  final inset = tokens.indicatorPadding.resolve(direction);
  final frame = scene.frame(switch (shape) {
    SmartIndicatorShape.fill => [
      for (final rect in areas ?? scene.geometry.rects) inset.deflateRect(rect),
    ],
    _ => _edgeAreas(scene, inset),
  });
  final rect = frame.rect;
  if (frame.opacity <= 0 || rect.width <= 0 || rect.height <= 0) return;

  final radius = math.min(
    shape == SmartIndicatorShape.fill
        ? look.radius ?? scene.indicatorRadius
        : tokens.data.indicatorRadius ?? rect.shortestSide / 2,
    rect.shortestSide / 2,
  );
  final body = RRect.fromRectAndRadius(rect, Radius.circular(radius));
  final path = frame.waist > 0 ? _dropPath(body, frame.waist) : null;
  final animation = scene.engine.isStill
      ? SmartTabAnimation.none
      : scene.engine.animation;
  final k = scene.engine.motion.intensity;
  final opacity = frame.opacity;

  paintShadows(
    canvas,
    body,
    look.shadows,
    opacity: opacity,
    cutOut: look.glass,
  );

  final colors =
      look.gradient ??
      (animation == SmartTabAnimation.gradient ? tokens.gradientColors : null);
  final color = look.color ?? tokens.indicatorColor;
  final fill = Paint();
  if (colors != null) {
    fill.shader = LinearGradient(
      colors: [for (final c in colors) c.withValues(alpha: c.a * opacity)],
      begin: AlignmentDirectional.centerStart.resolve(direction),
      end: AlignmentDirectional.centerEnd.resolve(direction),
      tileMode: TileMode.mirror,
    ).createShader(_gradientArea(scene, rect));
  } else {
    fill.color = color.withValues(alpha: color.a * opacity);
  }

  void draw(Paint paint) => path == null
      ? canvas.drawRRect(body, paint)
      : canvas.drawPath(path, paint);

  if (animation == SmartTabAnimation.glow) {
    final light = colors == null
        ? (color.a > 0.5 ? color : tokens.selectedColor)
        : colors[colors.length ~/ 2];
    draw(
      Paint()
        ..color = light.withValues(
          alpha: ((0.35 + 0.35 * frame.wave) * k * opacity).clamp(0.0, 1.0),
        )
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          6 + 8 * k * frame.wave,
        ),
    );
  }
  if (animation == SmartTabAnimation.blur && frame.wave > 0.02) {
    fill.maskFilter = MaskFilter.blur(BlurStyle.normal, 9 * k * frame.wave);
  }
  draw(fill);
  if (look.innerShadows.isNotEmpty) {
    paintInnerShadows(canvas, body, look.innerShadows);
  }
  if (look.border case final border? when look.borderWidth > 0) {
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = look.borderWidth
      ..color = border.withValues(alpha: border.a * opacity);
    path == null
        ? canvas.drawRRect(body.deflate(look.borderWidth / 2), line)
        : canvas.drawPath(path, line);
  }
  if (look.glass && !scene.highContrast) {
    // The bright edge would show the straight body behind a thin middle.
    paintGlassLight(
      canvas,
      body,
      tokens.glass,
      dark: scene.dark,
      strength: opacity * (1 - frame.waist).clamp(0.0, 1.0),
    );
  }
  if (animation == SmartTabAnimation.shimmer) {
    _paintShimmer(canvas, body, scene.motion.pulse, k);
  }
  if (animation == SmartTabAnimation.ripple) {
    _paintRipple(canvas, scene, areas ?? scene.geometry.rects, k);
  }
}

/// A line or a dot at the edge of each tab.
List<Rect> _edgeAreas(SmartTabScene scene, EdgeInsets inset) {
  final tokens = scene.tokens;
  final thick = tokens.indicatorThickness;
  return [
    for (final rect in scene.geometry.contentRects)
      () {
        final top = tokens.indicatorPosition == SmartIndicatorPosition.top
            ? rect.top + inset.top
            : rect.bottom - inset.bottom - thick;
        final width = tokens.indicatorShape == SmartIndicatorShape.dot
            ? thick
            : tokens.data.indicatorWidth ?? math.max(rect.width, 12.0);
        return Rect.fromCenter(
          center: Offset(rect.center.dx, top + thick / 2),
          width: width,
          height: thick,
        );
      }(),
  ];
}

/// The gradient belongs to the bar, so the colour changes on the way. Its area
/// is limited, or a single tab of a long bar would have only one colour.
Rect _gradientArea(SmartTabScene scene, Rect rect) {
  final rects = scene.geometry.rects;
  final bar = rects.first.expandToInclude(rects.last);
  final width = math.min(bar.width, rect.width * 2.4);
  final along = bar.width <= rect.width
      ? 0.0
      : ((rect.left - bar.left) / (bar.width - rect.width)).clamp(0.0, 1.0);
  return Rect.fromLTWH(
    rect.left - along * (width - rect.width),
    rect.top,
    width,
    rect.height,
  );
}

/// A body whose upper and lower edges are drawn in, like a drop that tears.
Path _dropPath(RRect body, double waist) {
  final rect = body.outerRect;
  final r = body.tlRadiusX;
  final corner = Radius.circular(r);
  final dip = rect.height * 0.5 * waist;
  final middle = rect.center.dx;
  final reach = (rect.width / 2 - r) * 0.5;
  return Path()
    ..moveTo(rect.left + r, rect.top)
    ..cubicTo(
      middle - reach,
      rect.top, //
      middle - reach,
      rect.top + dip,
      middle,
      rect.top + dip,
    )
    ..cubicTo(
      middle + reach,
      rect.top + dip, //
      middle + reach,
      rect.top,
      rect.right - r,
      rect.top,
    )
    ..arcToPoint(Offset(rect.right, rect.top + r), radius: corner)
    ..lineTo(rect.right, rect.bottom - r)
    ..arcToPoint(Offset(rect.right - r, rect.bottom), radius: corner)
    ..cubicTo(
      middle + reach,
      rect.bottom, //
      middle + reach,
      rect.bottom - dip,
      middle,
      rect.bottom - dip,
    )
    ..cubicTo(
      middle - reach,
      rect.bottom - dip, //
      middle - reach,
      rect.bottom,
      rect.left + r,
      rect.bottom,
    )
    ..arcToPoint(Offset(rect.left, rect.bottom - r), radius: corner)
    ..lineTo(rect.left, rect.top + r)
    ..arcToPoint(Offset(rect.left + r, rect.top), radius: corner)
    ..close();
}

void _paintShimmer(Canvas canvas, RRect body, double pulse, double k) {
  if (pulse <= 0 || pulse >= 1) return;
  final rect = body.outerRect;
  final band = math.max(rect.width * 0.45, 24.0);
  final x = rect.left - band + (rect.width + band * 2) * pulse;
  canvas.drawRRect(
    body,
    Paint()
      ..shader =
          LinearGradient(
            begin: const Alignment(-1, -0.4),
            end: const Alignment(1, 0.4),
            colors: [
              const Color(0x00FFFFFF),
              Color.from(
                alpha: (0.5 * k).clamp(0.0, 0.9),
                red: 1,
                green: 1,
                blue: 1,
              ),
              const Color(0x00FFFFFF),
            ],
          ).createShader(
            Rect.fromCenter(
              center: Offset(x, rect.center.dy),
              width: band,
              height: rect.height,
            ),
          ),
  );
}

void _paintRipple(
  Canvas canvas,
  SmartTabScene scene,
  List<Rect> areas,
  double k,
) {
  final pulse = scene.motion.pulse;
  final target = scene.motion.target;
  if (pulse <= 0 || pulse >= 1 || target < 0 || target >= areas.length) return;
  final area = areas[target];
  final radius = Radius.circular(
    math.min(scene.indicatorRadius, area.shortestSide / 2),
  );
  canvas
    ..save()
    ..clipRRect(RRect.fromRectAndRadius(area, radius))
    ..drawCircle(
      area.center,
      area.longestSide * 0.7 * Curves.easeOut.transform(pulse),
      Paint()
        ..color = scene.tokens.selectedColor.withValues(
          alpha: (0.28 * k * (1 - pulse)).clamp(0.0, 1.0),
        ),
    )
    ..restore();
}
