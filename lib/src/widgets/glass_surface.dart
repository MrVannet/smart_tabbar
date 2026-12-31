import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../enums/smart_tab_enums.dart';
import '../models/smart_glass_config.dart';
import '../painters/glass_painter.dart';
import '../painters/shadow_painter.dart';
import '../utils/glass_quality_monitor.dart';

/// A piece of glass that blurs what is behind it.
class GlassSurface extends StatefulWidget {
  /// Creates a piece of glass.
  const GlassSurface({
    super.key,
    required this.config,
    required this.tint,
    required this.radius,
    required this.shadows,
    required this.dark,
    required this.solid,
    required this.child,
  });

  /// The look.
  final SmartGlassConfig config;

  /// The colour, without its opacity.
  final Color tint;

  /// The corners.
  final double radius;

  /// The shadows around the glass.
  final List<BoxShadow> shadows;

  /// Whether the glass is dark. Light is weaker on it.
  final bool dark;

  /// Whether nothing may shine through, for high contrast.
  final bool solid;

  /// What is on the glass.
  final Widget child;

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

class _GlassSurfaceState extends State<GlassSurface> {
  final _monitor = GlassQualityMonitor.instance;

  @override
  void initState() {
    super.initState();
    _monitor
      ..acquire()
      ..addListener(_rebuild);
  }

  @override
  void dispose() {
    _monitor
      ..removeListener(_rebuild)
      ..release();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final config = widget.config;
    final blurred =
        !widget.solid &&
        config.blur > 0 &&
        switch (config.quality) {
          SmartGlassQuality.high => true,
          SmartGlassQuality.low => false,
          SmartGlassQuality.auto => _monitor.value,
        };
    final alpha = widget.solid
        ? 1.0
        // Without blur, the page would disturb the labels.
        : blurred || config.blur == 0
        ? config.opacity
        : 0.94;
    final surface = CustomPaint(
      painter: _GlassPainter(
        config,
        widget.tint.withValues(alpha: alpha),
        widget.radius,
        widget.dark,
        !widget.solid,
      ),
      child: widget.child,
    );
    return CustomPaint(
      painter: _GlassShadowPainter(widget.shadows, widget.radius),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.radius),
        child: blurred
            ? BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: config.blur,
                  sigmaY: config.blur,
                ),
                child: surface,
              )
            : surface,
      ),
    );
  }
}

class _GlassPainter extends CustomPainter {
  const _GlassPainter(
    this.config,
    this.color,
    this.radius,
    this.dark,
    this.light,
  );

  final SmartGlassConfig config;
  final Color color;
  final double radius;
  final bool dark;
  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..color = color);
    if (!light) return;
    paintGlassLight(
      canvas,
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      config,
      dark: dark,
    );
  }

  @override
  bool shouldRepaint(_GlassPainter oldDelegate) =>
      oldDelegate.config != config ||
      oldDelegate.color != color ||
      oldDelegate.radius != radius ||
      oldDelegate.dark != dark ||
      oldDelegate.light != light;
}

class _GlassShadowPainter extends CustomPainter {
  const _GlassShadowPainter(this.shadows, this.radius);

  final List<BoxShadow> shadows;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) => paintShadows(
    canvas,
    RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
    shadows,
    cutOut: true,
  );

  @override
  bool shouldRepaint(_GlassShadowPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.shadows != shadows;
}
