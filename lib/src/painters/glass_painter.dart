import 'package:flutter/widgets.dart';

import '../models/smart_glass_config.dart';

const _clear = Color(0x00FFFFFF);

Color _white(double alpha) =>
    Color.from(alpha: alpha.clamp(0.0, 1.0), red: 1, green: 1, blue: 1);

/// Paints the light on [shape]: a glow from above and a bright edge.
void paintGlassLight(
  Canvas canvas,
  RRect shape,
  SmartGlassConfig config, {
  required bool dark,
  double strength = 1,
}) {
  final rect = shape.outerRect;
  if (rect.isEmpty || strength <= 0) return;
  final k = strength * (dark ? 0.45 : 1);
  if (config.highlight > 0) {
    canvas.drawRRect(
      shape,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.45, 0.8, 1],
          colors: [
            _white(0.5 * config.highlight * k),
            _white(0.06 * config.highlight * k),
            _clear,
            _white(0.22 * config.highlight * k),
          ],
        ).createShader(rect),
    );
  }
  if (config.reflection > 0) {
    canvas.drawRRect(
      shape.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0, 0.35, 0.65, 1],
          colors: [
            _white((0.5 + config.reflection) * k),
            _white(0.25 * config.reflection * k),
            _white(0.12 * config.reflection * k),
            _white((0.25 + config.reflection) * k),
          ],
        ).createShader(rect),
    );
  }
}
