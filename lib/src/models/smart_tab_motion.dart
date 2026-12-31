import 'package:flutter/widgets.dart';

/// Timing and strength of the animations.
@immutable
class SmartTabMotion {
  /// Creates a motion.
  const SmartTabMotion({
    this.duration = const Duration(milliseconds: 380),
    this.curve = Curves.easeOutCubic,
    this.intensity = 1,
    this.enabled = true,
  }) : assert(intensity >= 0 && intensity <= 2, 'intensity is from 0 to 2');

  /// How long the way to another tab takes. For animations on a spring, about
  /// how long it takes to arrive.
  final Duration duration;

  /// The curve of the way. Animations on a spring do not use it.
  final Curve curve;

  /// The strength of stretching, bouncing, glowing and so on, from 0 to 2.
  final double intensity;

  /// Whether anything moves.
  final bool enabled;

  /// A copy with other values.
  SmartTabMotion copyWith({
    Duration? duration,
    Curve? curve,
    double? intensity,
    bool? enabled,
  }) => SmartTabMotion(
    duration: duration ?? this.duration,
    curve: curve ?? this.curve,
    intensity: intensity ?? this.intensity,
    enabled: enabled ?? this.enabled,
  );

  @override
  bool operator ==(Object other) =>
      other is SmartTabMotion &&
      other.duration == duration &&
      other.curve == curve &&
      other.intensity == intensity &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(duration, curve, intensity, enabled);
}
