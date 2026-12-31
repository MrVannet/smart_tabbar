import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../models/smart_tab_details.dart';
import '../themes/smart_tab_tokens.dart';
import 'smart_tab.dart';

/// The first letters of the first two words of [text].
String initialsOf(String text) => text
    .trim()
    .split(RegExp(r'\s+'))
    .where((word) => word.isNotEmpty)
    .take(2)
    .map((word) => word.characters.first.toUpperCase())
    .join();

/// The picture of [tab], with its icon or its initials until it is there.
class SmartTabPicture extends StatelessWidget {
  /// Creates a picture.
  const SmartTabPicture({
    super.key,
    required this.tab,
    required this.size,
    required this.color,
    required this.style,
    this.icon,
  });

  /// The tab.
  final SmartTab tab;

  /// The width and the height.
  final double size;

  /// The colour of the icon or the initials.
  final Color color;

  /// The text style of the initials.
  final TextStyle style;

  /// The icon. Defaults to the one of [tab].
  final IconData? icon;

  Widget _fallback() {
    if (tab.leading case final leading?) return Center(child: leading);
    if (icon ?? tab.icon case final icon?) {
      return Center(
        child: Icon(icon, size: size * 0.5, color: color),
      );
    }
    return Center(
      child: Text(
        initialsOf(tab.label ?? '?'),
        maxLines: 1,
        textScaler: TextScaler.noScaling,
        style: style.copyWith(color: color, fontSize: size * 0.36),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final image = tab.image;
    return SizedBox.square(
      dimension: size,
      child: image == null
          ? _fallback()
          : Image(
              image: image,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              frameBuilder: (context, child, frame, synchronous) =>
                  synchronous || frame != null ? child : _fallback(),
              errorBuilder: (context, error, stack) => _fallback(),
            ),
    );
  }
}

/// A picture with a ring that is drawn while its tab gets selected.
class SmartTabAvatar extends StatelessWidget {
  /// Creates an avatar.
  const SmartTabAvatar({
    super.key,
    required this.details,
    required this.tokens,
  });

  /// The state of the tab.
  final SmartTabDetails details;

  /// The look.
  final SmartTabTokens tokens;

  static const _gap = 2.5;

  /// The size with the ring and the gap in between.
  static double outerSize(SmartTabTokens tokens) =>
      tokens.avatarSize + (tokens.ringWidth + _gap) * 2;

  @override
  Widget build(BuildContext context) {
    final size = tokens.avatarSize;
    final radius = BorderRadius.circular(switch (tokens.avatarShape) {
      SmartAvatarShape.circle => size / 2,
      SmartAvatarShape.rounded => size * 0.3,
      SmartAvatarShape.square => 0,
    });
    return CustomPaint(
      painter: _RingPainter(
        progress: details.progress,
        colors: tokens.gradientColors,
        width: tokens.ringWidth,
        radius: radius.topLeft.x == 0 ? 0 : radius.topLeft.x + _gap,
        dimmed: !details.tab.enabled,
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.ringWidth + _gap),
        child: Opacity(
          opacity: details.tab.enabled ? 1 : 0.45,
          child: ClipRRect(
            borderRadius: radius,
            child: ColoredBox(
              color: tokens.backgroundColor,
              child: SmartTabPicture(
                tab: details.tab,
                size: size,
                color: details.iconColor,
                style: details.labelStyle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.colors,
    required this.width,
    required this.radius,
    required this.dimmed,
  });

  final double progress;
  final List<Color> colors;
  final double width;
  final double radius;
  final bool dimmed;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || width <= 0 || dimmed) return;
    final rect = (Offset.zero & size).deflate(width / 2);
    final ring = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(radius == 0 ? 0 : radius + width / 2),
        ),
      );
    final metric = ring.computeMetrics().first;
    canvas.drawPath(
      progress >= 1 ? ring : metric.extractPath(0, metric.length * progress),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: [...colors, colors.first],
          transform: GradientRotation(math.pi * 2 * progress - math.pi / 2),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.colors != colors ||
      oldDelegate.width != width ||
      oldDelegate.radius != radius ||
      oldDelegate.dimmed != dimmed;
}
