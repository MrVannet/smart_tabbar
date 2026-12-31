import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../models/smart_tab_motion.dart';
import '../utils/smart_tab_geometry.dart';

/// How the content of a tab is drawn at one moment.
@immutable
class SmartTabItemMotion {
  /// Creates a moment.
  const SmartTabItemMotion({
    this.scale = 1,
    this.offset = Offset.zero,
    this.opacity = 1,
  });

  /// The size.
  final double scale;

  /// How far it is moved.
  final Offset offset;

  /// The opacity.
  final double opacity;

  @override
  bool operator ==(Object other) =>
      other is SmartTabItemMotion &&
      other.scale == scale &&
      other.offset == offset &&
      other.opacity == opacity;

  @override
  int get hashCode => Object.hash(scale, offset, opacity);
}

/// How the indicator is drawn at one moment.
@immutable
class SmartIndicatorFrame {
  /// Creates a moment.
  const SmartIndicatorFrame(
    this.rect, {
    this.opacity = 1,
    this.waist = 0,
    this.wave = 0,
  });

  /// The area.
  final Rect rect;

  /// The opacity.
  final double opacity;

  /// How thin the middle is, from 0 to 1.
  final double waist;

  /// Rises from 0 to 1 on the way and falls back to 0 on arrival.
  final double wave;
}

/// Turns a [SmartTabAnimation] and a [SmartTabMotion] into movement.
///
/// It holds no state, so every style can share it.
@immutable
class SmartTabEngine {
  /// Creates an engine. With [reduced], everything jumps to its end.
  const SmartTabEngine({
    required this.animation,
    this.motion = const SmartTabMotion(),
    this.reduced = false,
  });

  /// The kind of movement.
  final SmartTabAnimation animation;

  /// Timing and strength.
  final SmartTabMotion motion;

  /// Whether the user asked for less movement.
  final bool reduced;

  /// Whether nothing moves.
  bool get isStill =>
      reduced ||
      !motion.enabled ||
      motion.duration == Duration.zero ||
      animation == SmartTabAnimation.none;

  /// Whether the indicator changes in place instead of travelling.
  bool get isInPlace =>
      animation == SmartTabAnimation.fade ||
      animation == SmartTabAnimation.scale;

  /// The spring of this animation, or null when it follows a curve.
  SpringDescription? get spring {
    final bounce = switch (animation) {
      SmartTabAnimation.spring => 0.28,
      SmartTabAnimation.elastic => 0.36,
      SmartTabAnimation.magnetic => 0.16,
      _ => null,
    };
    if (bounce == null) return null;
    return SpringDescription.withDurationAndBounce(
      duration: motion.duration,
      bounce: bounce * motion.intensity,
    );
  }

  /// The curve when there is no [spring].
  Curve get curve => switch (animation) {
    SmartTabAnimation.bounce => Curves.bounceOut,
    // The shape of the drop already speeds up and slows down.
    SmartTabAnimation.liquidMorph => Curves.easeOutSine,
    _ => motion.curve,
  };

  /// Where the indicator is while a finger is at [position].
  double follow(double position) {
    if (isStill) return position.roundToDouble();
    if (animation != SmartTabAnimation.magnetic) return position;
    // Stays near a tab, then snaps over to the next one.
    final base = position.floorToDouble();
    return base + Curves.easeInOutCubic.transform(position - base);
  }

  /// The look of the content of the tab at [index].
  ///
  /// [progress] is how far it is selected, [position] is where the indicator
  /// is, and [pulse] runs from 0 to 1 once after each selection.
  SmartTabItemMotion itemMotion({
    required int index,
    required double progress,
    required double position,
    required double pulse,
    required bool rtl,
  }) {
    if (isStill) return const SmartTabItemMotion();
    final k = motion.intensity;
    final p = progress.clamp(0.0, 1.0);
    final target = p > 0.5;
    switch (animation) {
      case SmartTabAnimation.spring || SmartTabAnimation.liquidMorph:
        return SmartTabItemMotion(scale: 1 + 0.05 * k * p);
      case SmartTabAnimation.elastic:
        final wave = target ? math.sin(2 * math.pi * pulse) * (1 - pulse) : 0;
        return SmartTabItemMotion(scale: 1 + 0.1 * k * wave);
      case SmartTabAnimation.scale:
        return SmartTabItemMotion(scale: 1 + 0.08 * k * p);
      case SmartTabAnimation.bounce:
        if (!target) return const SmartTabItemMotion();
        final hop = math.sin(2 * math.pi * pulse).abs() * (1 - pulse);
        return SmartTabItemMotion(offset: Offset(0, -5 * k * hop));
      case SmartTabAnimation.fade || SmartTabAnimation.blur:
        final dip = math.sin(math.pi * p);
        return SmartTabItemMotion(
          opacity: (1 - 0.45 * k * dip).clamp(0.1, 1.0),
        );
      case SmartTabAnimation.magnetic:
        // Neighbours lean towards the indicator while it comes closer.
        final distance = position - index;
        if (distance.abs() >= 1.5) return const SmartTabItemMotion();
        final pull = math.sin(math.pi * distance / 1.5) * (rtl ? -1 : 1);
        final near = distance.abs() < 1 ? distance.abs() : 1.0;
        return SmartTabItemMotion(offset: Offset(4 * k * pull * near, 0));
      case SmartTabAnimation.none ||
          SmartTabAnimation.slide ||
          SmartTabAnimation.ripple ||
          SmartTabAnimation.gradient ||
          SmartTabAnimation.glow ||
          SmartTabAnimation.shimmer:
        return const SmartTabItemMotion();
    }
  }

  /// The look of the indicator at [position], on its way [from] a tab [to]
  /// another one.
  SmartIndicatorFrame frame(
    List<Rect> rects, {
    required double position,
    required double from,
    required double to,
  }) {
    final rect = SmartTabGeometry.rectAt(rects, position);
    if (isStill || (from - to).abs() < 1e-6) return SmartIndicatorFrame(rect);
    final travel = ((position - from) / (to - from)).clamp(0.0, 1.0);
    final wave = math.sin(math.pi * travel);
    final k = motion.intensity;
    switch (animation) {
      case SmartTabAnimation.elastic:
        return SmartIndicatorFrame(
          Rect.fromCenter(
            center: rect.center,
            width: rect.width * (1 + 0.3 * k * wave),
            height: rect.height * (1 - 0.16 * k * wave),
          ),
          wave: wave,
        );
      case SmartTabAnimation.liquidMorph:
        final start = SmartTabGeometry.rectAt(rects, from);
        final end = SmartTabGeometry.rectAt(rects, to);
        final lag = 0.5 * k.clamp(0.0, 1.6);
        final lead = math.pow(travel, 1 / (1 + lag)).toDouble();
        final trail = math.pow(travel, 1 + 2 * lag).toDouble();
        final right = end.center.dx > start.center.dx;
        final squeeze = rect.height * 0.05 * k * wave;
        return SmartIndicatorFrame(
          Rect.fromLTRB(
            start.left + (end.left - start.left) * (right ? trail : lead),
            rect.top + squeeze,
            start.right + (end.right - start.right) * (right ? lead : trail),
            rect.bottom - squeeze,
          ),
          waist: (0.45 * k * wave).clamp(0.0, 0.8),
          wave: wave,
        );
      case SmartTabAnimation.fade || SmartTabAnimation.scale:
        final leaving = travel < 0.5;
        final amount = (travel * 2 - 1).abs();
        final still = SmartTabGeometry.rectAt(rects, leaving ? from : to);
        final size = animation == SmartTabAnimation.fade
            ? 1.0
            : 1 - (1 - amount) * (0.5 + 0.25 * k);
        return SmartIndicatorFrame(
          Rect.fromCenter(
            center: still.center,
            width: still.width * size,
            height: still.height * size,
          ),
          opacity: amount,
          wave: wave,
        );
      case _:
        return SmartIndicatorFrame(rect, wave: wave);
    }
  }
}
