import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../animations/smart_tab_engine.dart';
import '../enums/smart_tab_enums.dart';
import '../models/smart_tab_details.dart';
import '../styles/smart_tab_style_delegate.dart';

/// One tab of the bar: reacts to touch, mouse and keyboard, and rebuilds only
/// when its own look changes.
class SmartTabItem extends StatefulWidget {
  /// Creates a tab.
  const SmartTabItem({
    super.key,
    required this.index,
    required this.scene,
    required this.delegate,
    required this.focusNode,
    required this.textScaler,
    required this.semanticHint,
    required this.onTap,
    this.builder,
  });

  /// The place of the tab.
  final int index;

  /// The state of the bar.
  final SmartTabScene scene;

  /// The style.
  final SmartTabStyleDelegate delegate;

  /// The focus of this tab.
  final FocusNode focusNode;

  /// The text scale that fits.
  final TextScaler textScaler;

  /// Such as "Tab 1 of 3".
  final String? semanticHint;

  /// Selects the tab.
  final VoidCallback onTap;

  /// Replaces the content.
  final SmartTabBuilder? builder;

  @override
  State<SmartTabItem> createState() => _SmartTabItemState();
}

class _SmartTabItemState extends State<SmartTabItem> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;
  late double _progress;
  late double _reached;
  late SmartTabItemMotion _motion;

  @override
  void initState() {
    super.initState();
    _read();
    widget.scene.motion.addListener(_onMotion);
  }

  @override
  void didUpdateWidget(SmartTabItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.scene.motion, widget.scene.motion)) {
      oldWidget.scene.motion.removeListener(_onMotion);
      widget.scene.motion.addListener(_onMotion);
    }
    _read();
  }

  @override
  void dispose() {
    widget.scene.motion.removeListener(_onMotion);
    super.dispose();
  }

  void _read() {
    final scene = widget.scene;
    final progress = scene.motion.progressOf(widget.index);
    final reached = scene.reached(widget.index);
    final motion = scene.engine.itemMotion(
      index: widget.index,
      progress: progress,
      position: scene.motion.position,
      pulse: scene.motion.pulse,
      rtl: scene.rtl,
    );
    _progress = progress;
    _reached = reached;
    _motion = motion;
  }

  void _onMotion() {
    final old = (_progress, _reached, _motion);
    _read();
    if (old != (_progress, _reached, _motion)) setState(() {});
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.scene;
    final tokens = scene.tokens;
    final tab = scene.tabs[widget.index];
    final enabled = tab.enabled;
    final labelColor = enabled
        ? tokens.labelColor(_progress)
        : tokens.disabledColor;
    final details = SmartTabDetails(
      index: widget.index,
      tab: tab,
      progress: _progress,
      reached: _reached,
      isSelected: scene.motion.target == widget.index,
      isHovered: _hovered,
      isFocused: _focused,
      isPressed: _pressed,
      labelStyle: TextStyle.lerp(
        tokens.unselectedLabelStyle,
        tokens.labelStyle,
        _progress,
      )!.copyWith(color: labelColor),
      iconColor: enabled ? tokens.iconColor(_progress) : tokens.disabledColor,
      iconSize: tokens.iconSize,
      textScaler: widget.textScaler,
    );
    Widget content = tab.child == null
        ? widget.delegate.content(details, scene)
        : DefaultTextStyle.merge(
            style: details.labelStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: IconTheme.merge(
              data: IconThemeData(
                color: details.iconColor,
                size: details.iconSize,
              ),
              child: Center(child: tab.child),
            ),
          );
    if (widget.builder case final builder?) {
      content = builder(context, details, content);
    }
    content = Padding(padding: tokens.tabPadding, child: content);
    // Always the same widgets, so that the content keeps its state.
    content = Opacity(
      opacity: _motion.opacity,
      child: Transform.translate(
        offset: _motion.offset,
        child: Transform.scale(
          scale: _motion.scale * (_pressed && !scene.engine.isStill ? 0.96 : 1),
          child: content,
        ),
      ),
    );

    final selected = scene.motion.target == widget.index;
    final overlay = _pressed
        ? 0.1
        : _hovered
        ? 0.06
        : 0.0;
    final label = tab.effectiveSemanticLabel;
    return Semantics(
      container: true,
      role: SemanticsRole.tab,
      selected: selected,
      enabled: enabled,
      label: label == null
          ? widget.semanticHint
          : [label, ?widget.semanticHint].join('\n'),
      onTap: enabled ? widget.onTap : null,
      child: FocusableActionDetector(
        enabled: enabled,
        focusNode: widget.focusNode,
        includeFocusSemantics: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        onShowHoverHighlight: (value) => setState(() => _hovered = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap(),
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: enabled ? widget.onTap : null,
          onTapDown: enabled ? (_) => _setPressed(true) : null,
          onTapUp: enabled ? (_) => _setPressed(false) : null,
          onTapCancel: enabled ? () => _setPressed(false) : null,
          child: CustomPaint(
            painter: _StatePainter(
              overlay: enabled
                  ? labelColor.withValues(alpha: overlay)
                  : const Color(0x00000000),
              ring: _focused ? tokens.focusColor : null,
              radius: widget.delegate.hasSurface
                  ? scene.indicatorRadius
                  : tokens.borderRadius,
              inset: tokens.indicatorShape == SmartIndicatorShape.fill
                  ? tokens.indicatorPadding.resolve(Directionality.of(context))
                  : EdgeInsets.zero,
            ),
            child: tab.child == null || tab.semanticLabel != null
                ? ExcludeSemantics(child: content)
                : content,
          ),
        ),
      ),
    );
  }
}

/// Paints the marks of hover, touch and keyboard focus.
class _StatePainter extends CustomPainter {
  const _StatePainter({
    required this.overlay,
    required this.ring,
    required this.radius,
    required this.inset,
  });

  final Color overlay;
  final Color? ring;
  final double radius;
  final EdgeInsets inset;

  @override
  void paint(Canvas canvas, Size size) {
    if (overlay.a == 0 && ring == null) return;
    final rect = inset.deflateRect(Offset.zero & size);
    final shape = RRect.fromRectAndRadius(
      rect,
      Radius.circular(radius.clamp(0, rect.shortestSide / 2)),
    );
    if (overlay.a > 0) canvas.drawRRect(shape, Paint()..color = overlay);
    if (ring case final ring?) {
      canvas.drawRRect(
        shape.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = ring,
      );
    }
  }

  @override
  bool shouldRepaint(_StatePainter oldDelegate) =>
      oldDelegate.overlay != overlay ||
      oldDelegate.ring != ring ||
      oldDelegate.radius != radius ||
      oldDelegate.inset != inset;
}
