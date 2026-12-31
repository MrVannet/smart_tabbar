import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../enums/smart_tab_enums.dart';
import '../indicators/smart_indicator_painter.dart';
import '../models/smart_tab_details.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import '../utils/smart_tab_colors.dart';
import '../utils/smart_tab_geometry.dart';
import '../widgets/smart_tab_content.dart';
import 'smart_tab_style_delegate.dart';

/// `SmartTabStyle.connected`.
class ConnectedTabStyle extends SmartTabStyleDelegate {
  /// Creates the style.
  const ConnectedTabStyle();

  /// The space around a node for the halo of the selected one.
  static const _halo = 5.0;

  @override
  SmartTabAnimation get animation => SmartTabAnimation.slide;

  @override
  bool get hasSurface => false;

  @override
  SmartTabThemeData defaults(SmartTabStyleInput input) =>
      baseTabTheme(input).copyWith(
        backgroundColor: input.scheme.surfaceContainerHighest,
        selectedColor: input.scheme.onSurface,
        selectedIconColor: input.onAccent,
        labelStyle: baseTabTheme(input).labelStyle!.copyWith(fontSize: 13),
        height: 80,
        padding: EdgeInsets.zero,
        tabPadding: const EdgeInsets.symmetric(horizontal: 8),
        minTabWidth: 84,
        iconSize: 18,
        iconSpacing: 4,
        borderRadius: 14,
      );

  @override
  double contentHeight(SmartTabTokens tokens, SmartTabContentSize size) =>
      tokens.nodeSize +
      _halo * 2 +
      (size.hasLabel ? tokens.iconSpacing + size.labelHeight : 0);

  @override
  double minContentWidth(SmartTabTokens tokens, SmartTabContentSize size) =>
      tokens.nodeSize + _halo * 2;

  static Offset _node(SmartTabScene scene, Rect rect) => Offset(
    rect.center.dx,
    scene.contentTop + _halo + scene.tokens.nodeSize / 2,
  );

  @override
  void paint(Canvas canvas, SmartTabScene scene) {
    final tokens = scene.tokens;
    final rects = scene.geometry.rects;
    if (rects.isEmpty) return;
    final nodes = [for (final rect in rects) _node(scene, rect)];
    final line = Paint()
      ..strokeWidth = tokens.lineThickness
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(nodes.first, nodes.last, line..color = tokens.lineColor);
    if (scene.showProgress) {
      final last = rects.length - 1.0;
      final here = SmartTabGeometry.rectAt(
        rects,
        scene.motion.position.clamp(0.0, last),
      );
      canvas.drawLine(
        nodes.first,
        _node(scene, here),
        line..color = tokens.indicatorColor,
      );
    }
    final size = tokens.nodeSize;
    paintIndicator(
      canvas,
      scene,
      SmartIndicatorLook(
        color: tokens.indicatorShape == SmartIndicatorShape.fill
            ? tokens.indicatorColor.withValues(alpha: 0.24)
            : null,
        radius: size,
      ),
      areas: [
        for (final node in nodes)
          Rect.fromCircle(center: node, radius: size / 2 + _halo),
      ],
    );
    for (final (i, node) in nodes.indexed) {
      final (color, _) = _look(scene, i);
      canvas.drawCircle(node, size / 2, Paint()..color = color);
      final open = 1 - _filled(scene, i);
      if (open > 0 && tokens.borderWidth > 0) {
        canvas.drawCircle(
          node,
          size / 2 - tokens.borderWidth / 2,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = tokens.borderWidth
            ..color = tokens.borderColor.withValues(
              alpha: tokens.borderColor.a * open,
            ),
        );
      }
    }
  }

  static double _filled(SmartTabScene scene, int index) {
    final tab = scene.tabs[index];
    return switch (tab.progress) {
      SmartTabProgress.completed || SmartTabProgress.error => 1,
      SmartTabProgress.pending => scene.motion.progressOf(index),
      null => tab.enabled ? scene.reached(index) : 0,
    };
  }

  /// The colours of a node and of what is on it.
  static (Color, Color) _look(SmartTabScene scene, int index) {
    final tokens = scene.tokens;
    final tab = scene.tabs[index];
    if (tab.progress == SmartTabProgress.error) {
      return (tokens.badgeColor, tokens.badgeTextColor);
    }
    final filled = _filled(scene, index);
    final open = tab.enabled
        ? tokens.data.unselectedIconColor ?? tokens.unselectedColor
        : tokens.disabledColor;
    return (
      Color.lerp(tokens.backgroundColor, tokens.indicatorColor, filled)!,
      Color.lerp(
        open,
        tokens.data.selectedIconColor ?? readableOn(tokens.indicatorColor),
        filled,
      )!,
    );
  }

  @override
  Widget content(SmartTabDetails details, SmartTabScene scene) {
    final tokens = scene.tokens;
    final tab = details.tab;
    final (_, color) = _look(scene, details.index);
    final size = math.min(tokens.iconSize, tokens.nodeSize);
    final done =
        tab.progress == SmartTabProgress.completed ||
        (tab.progress == null &&
            tab.enabled &&
            scene.showProgress &&
            details.reached == 1 &&
            details.progress < 0.5);
    final Widget symbol;
    if (tab.progress == SmartTabProgress.error) {
      symbol = Icon(Icons.close_rounded, size: size, color: color);
    } else if (done) {
      symbol = Icon(Icons.check_rounded, size: size, color: color);
    } else if (SmartTabSymbol.has(tab)) {
      symbol = SmartTabSymbol(details: details, size: size, color: color);
    } else {
      symbol = Text(
        '${details.index + 1}',
        style: details.labelStyle.copyWith(color: color),
        textScaler: TextScaler.noScaling,
      );
    }
    return Padding(
      padding: EdgeInsets.only(top: scene.contentTop + _halo),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SmartTabWithBadge(
            tab: tab,
            tokens: tokens,
            size: tokens.nodeSize,
            child: SizedBox.square(
              dimension: tokens.nodeSize,
              child: Center(child: symbol),
            ),
          ),
          if (tab.label case final label?) ...[
            SizedBox(height: _halo + tokens.iconSpacing),
            Flexible(child: SmartTabLabel(label, details: details)),
          ],
        ],
      ),
    );
  }
}
