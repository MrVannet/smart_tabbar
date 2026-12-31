import 'dart:math' as math;
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/smart_tab_engine.dart';
import '../controllers/smart_tab_motion_controller.dart';
import '../enums/smart_tab_enums.dart';
import '../models/smart_tab_details.dart';
import '../models/smart_tab_motion.dart';
import '../styles/smart_tab_style_delegate.dart';
import '../styles/smart_tab_styles.dart';
import '../themes/smart_tab_theme.dart';
import '../themes/smart_tab_theme_data.dart';
import '../themes/smart_tab_tokens.dart';
import '../utils/smart_tab_colors.dart';
import '../utils/smart_tab_geometry.dart';
import 'smart_tab.dart';
import 'smart_tab_frame.dart';
import 'smart_tab_item.dart';
import 'smart_tab_row.dart';

/// A tab bar in one of 13 styles.
///
/// It works like the [TabBar] of Flutter: with a [TabController], with a
/// [DefaultTabController] above it, and together with a [TabBarView]. Without
/// any of them, it keeps the selection by itself and reports it to [onChanged].
///
/// ```dart
/// SmartTabBar(
///   style: SmartTabStyle.floatingPill,
///   tabs: const [
///     SmartTab(label: 'Overview', icon: Icons.dashboard_outlined),
///     SmartTab(label: 'Activity', badgeCount: 5),
///   ],
///   onChanged: (index) => debugPrint('Selected tab: $index'),
/// )
/// ```
class SmartTabBar extends StatefulWidget implements PreferredSizeWidget {
  /// Creates a tab bar.
  const SmartTabBar({
    super.key,
    required this.tabs,
    this.controller,
    this.style = SmartTabStyle.liquidGlass,
    this.animation,
    this.motion = const SmartTabMotion(),
    this.layout,
    this.height,
    this.borderRadius,
    this.theme,
    this.alignment = AlignmentDirectional.center,
    this.enableHapticFeedback = false,
    this.showProgress = true,
    this.skipDisabledTabs = true,
    this.tabBuilder,
    this.indicatorBuilder,
    this.scrollController,
    this.semanticLabel,
    this.onChanged,
    this.onTap,
  });

  /// The tabs. Their number must match the length of the controller.
  final List<SmartTab> tabs;

  /// What holds the selected index. Defaults to the nearest
  /// [DefaultTabController]. The bar never disposes it.
  final TabController? controller;

  /// The look.
  final SmartTabStyle style;

  /// How the selection moves. Each [style] has its own default.
  final SmartTabAnimation? animation;

  /// Timing and strength of the [animation].
  final SmartTabMotion motion;

  /// How the tabs share the width. Defaults to [SmartTabLayout.auto], or to
  /// [SmartTabLayout.scrollable] for chips and avatars.
  final SmartTabLayout? layout;

  /// The height. Text and pictures get smaller when they do not fit. Without a height, the bar
  /// gets higher for large text, except in an [AppBar].
  final double? height;

  /// The corners of the bar, or of each tab when the style has no surface.
  final double? borderRadius;

  /// Colours, sizes and shapes. Used on top of [SmartTabTheme].
  final SmartTabThemeData? theme;

  /// Where the bar is when it is narrower than its place.
  final AlignmentGeometry alignment;

  /// Whether a tap can be felt.
  final bool enableHapticFeedback;

  /// Whether [SmartTabStyle.connected] shows the steps before the selected one
  /// as done.
  final bool showProgress;

  /// Whether a swipe that ends on a disabled tab goes on to the next enabled
  /// one. The same happens when `controller.index` is set to a disabled tab.
  final bool skipDisabledTabs;

  /// Builds the content of each tab.
  final SmartTabBuilder? tabBuilder;

  /// Builds the indicator, instead of the one of the [style].
  final SmartIndicatorBuilder? indicatorBuilder;

  /// Controls the scroll position. The bar never disposes it.
  final ScrollController? scrollController;

  /// The name of the bar for screen readers.
  final String? semanticLabel;

  /// Called with the index when another tab is selected, by a tap, a swipe, the
  /// keyboard or the controller.
  final ValueChanged<int>? onChanged;

  /// Called with the index of each tapped tab, also when it is selected
  /// already.
  final ValueChanged<int>? onTap;

  @override
  Size get preferredSize => Size.fromHeight(
    height ?? theme?.height ?? delegateOf(style).defaults(_plainInput).height!,
  );

  // Only for the height, which does not depend on the colours.
  static const _plainInput = SmartTabStyleInput(
    scheme: ColorScheme.light(),
    textStyle: TextStyle(),
    overrides: SmartTabThemeData(),
    highContrast: false,
  );

  @override
  State<SmartTabBar> createState() => _SmartTabBarState();
}

class _SmartTabBarState extends State<SmartTabBar>
    with TickerProviderStateMixin {
  final _geometry = SmartTabGeometry();
  late final SmartTabMotionController _motion;
  TabController? _ownController;
  ScrollController? _ownScroll;
  TabController? _controller;
  List<FocusNode> _nodes = const [];
  double _leadingInset = 0;
  bool _placed = false;

  // The last measured line of text.
  Object? _measuredKey;
  double _measuredHeight = 0;

  ScrollController get _scroll =>
      widget.scrollController ?? (_ownScroll ??= ScrollController());

  @override
  void initState() {
    super.initState();
    _motion = SmartTabMotionController(
      vsync: this,
      engine: _engine(reduced: false),
      onIndexChanged: _onIndexChanged,
      onSettled: _onSettled,
    )..addListener(_followScroll);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _connect();
  }

  @override
  void didUpdateWidget(SmartTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _connect();
    if (oldWidget.style != widget.style ||
        oldWidget.layout != widget.layout ||
        oldWidget.tabs.length != widget.tabs.length) {
      _showSelected(jump: true);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    _ownController?.dispose();
    _ownScroll?.dispose();
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  SmartTabEngine _engine({required bool reduced}) => SmartTabEngine(
    animation: widget.animation ?? delegateOf(widget.style).animation,
    motion: widget.motion,
    reduced: reduced,
  );

  /// Finds the controller and follows it.
  void _connect() {
    final count = widget.tabs.length;
    final given = widget.controller ?? DefaultTabController.maybeOf(context);
    final TabController next;
    final old = _ownController;
    if (given != null) {
      next = given;
    } else if (old != null && old.length == count) {
      next = old;
    } else {
      next = TabController(
        length: count,
        initialIndex: old == null || count == 0
            ? 0
            : math.min(old.index, count - 1),
        vsync: this,
      );
    }
    final changed = !identical(next, _controller);
    _motion
      ..engine = _engine(reduced: MediaQuery.disableAnimationsOf(context))
      ..attach(next);
    if (!identical(old, next)) {
      _ownController = given == null ? next : null;
      old?.dispose();
    }
    _controller = next;
    if (_nodes.length != count) {
      for (final node in _nodes.skip(count)) {
        node.dispose();
      }
      _nodes = [
        ..._nodes.take(count),
        for (var i = _nodes.length; i < count; i++)
          FocusNode(debugLabel: 'SmartTab $i'),
      ];
    }
    _updateTraversal();
    if (changed) _showSelected(jump: true);
  }

  /// The bar is one stop for the Tab key. The arrow keys move inside of it.
  void _updateTraversal() {
    final selected = _controller!.index;
    final stop = selected < widget.tabs.length && widget.tabs[selected].enabled
        ? selected
        : widget.tabs.indexWhere((tab) => tab.enabled);
    for (final (i, node) in _nodes.indexed) {
      node.skipTraversal = i != stop;
    }
  }

  void _onIndexChanged(int index) {
    if (!mounted) return;
    _updateTraversal();
    // The selected tab changes for screen readers even without animations.
    setState(() {});
    if (index < widget.tabs.length) widget.onChanged?.call(index);
  }

  void _onSettled(int index) {
    if (!widget.skipDisabledTabs ||
        index >= widget.tabs.length ||
        widget.tabs[index].enabled) {
      return;
    }
    // The pages are still handling the end of the swipe.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = _controller;
      if (!mounted ||
          controller == null ||
          controller.index != index ||
          controller.indexIsChanging ||
          index >= widget.tabs.length ||
          widget.tabs[index].enabled) {
        return;
      }
      final step = controller.previousIndex > index ? -1 : 1;
      final next = _nextEnabled(index, step) ?? _nextEnabled(index, -step);
      if (next != null) _moveTo(next);
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  int? _nextEnabled(int from, int step) {
    for (var i = from + step; i >= 0 && i < widget.tabs.length; i += step) {
      if (widget.tabs[i].enabled) return i;
    }
    return null;
  }

  void _moveTo(int index) {
    final engine = _motion.engine;
    _controller!.animateTo(
      index,
      duration: engine.isStill ? Duration.zero : engine.motion.duration,
    );
  }

  void _select(int index) {
    if (!widget.tabs[index].enabled) return;
    if (widget.enableHapticFeedback) HapticFeedback.selectionClick();
    _moveTo(index);
    widget.onTap?.call(index);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final focused = _nodes.indexWhere((node) => node.hasPrimaryFocus);
    if (focused < 0) return KeyEventResult.ignored;
    final forward = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final next = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => _nextEnabled(focused, forward),
      LogicalKeyboardKey.arrowLeft => _nextEnabled(focused, -forward),
      LogicalKeyboardKey.home => _nextEnabled(-1, 1),
      LogicalKeyboardKey.end => _nextEnabled(widget.tabs.length, -1),
      _ => -1,
    };
    if (next == -1) return KeyEventResult.ignored;
    if (next != null && next != focused) {
      _nodes[next].requestFocus();
      _moveTo(next);
    }
    return KeyEventResult.handled;
  }

  int? _shown;

  void _followScroll() {
    // Called for every frame of an animation, so it leaves early.
    if (_shown == _motion.target) return;
    _showSelected();
  }

  /// Scrolls until the selected tab is in the middle.
  void _showSelected({bool jump = false}) {
    _shown = _motion.target;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final index = _motion.target;
      if (!mounted ||
          !_scroll.hasClients ||
          index < 0 ||
          index >= _geometry.rects.length) {
        return;
      }
      final position = _scroll.position;
      final rect = _geometry.rects[index];
      final width = position.maxScrollExtent + position.viewportDimension;
      final center = _leadingInset + rect.center.dx;
      final start = Directionality.of(context) == TextDirection.rtl
          ? width - center
          : center;
      final offset = (start - position.viewportDimension / 2).clamp(
        0.0,
        position.maxScrollExtent,
      );
      if ((offset - position.pixels).abs() < 0.5) return;
      if (jump || !_placed || _motion.engine.isStill) {
        position.jumpTo(offset);
      } else {
        position.animateTo(
          offset,
          duration: _motion.engine.motion.duration,
          curve: Curves.easeOutCubic,
        );
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _placed = true);
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// The height of a line with every label, which depends on the script.
  double _labelHeight(TextStyle style, TextScaler scaler) {
    final text = [for (final tab in widget.tabs) ?tab.label].join(' ');
    final locale = Localizations.maybeLocaleOf(context);
    final key = (text, style, scaler, locale);
    if (key != _measuredKey) {
      final painter = TextPainter(
        text: TextSpan(text: text.isEmpty ? ' ' : text, style: style),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        locale: locale,
        maxLines: 1,
      )..layout();
      _measuredKey = key;
      _measuredHeight = painter.height;
      painter.dispose();
    }
    return _measuredHeight;
  }

  double _contentHeight(
    SmartTabStyleDelegate delegate,
    SmartTabTokens tokens,
    TextScaler scaler,
  ) => delegate.contentHeight(
    tokens,
    SmartTabContentSize(widget.tabs, _labelHeight(tokens.labelStyle, scaler)),
  );

  bool _checkLength() {
    final length = _controller!.length;
    if (length == widget.tabs.length) return true;
    throw FlutterError.fromParts([
      ErrorSummary('The number of tabs does not match the TabController.'),
      ErrorDescription(
        'SmartTabBar has ${widget.tabs.length} tabs, but its '
        '${widget.controller == null ? 'DefaultTabController' : 'controller'} '
        'has a length of $length.',
      ),
      ErrorHint(
        'When tabs are added or removed, create a new TabController with the '
        'new length in the same setState, or change the length of the '
        'DefaultTabController.',
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    assert(_checkLength());
    final count = math.min(widget.tabs.length, _controller!.length);
    final delegate = delegateOf(widget.style);
    final theme = Theme.of(context);
    final scheme = schemeOf(context);
    final highContrast = MediaQuery.highContrastOf(context);
    final overrides = SmartTabTheme.of(context)
        .merge(widget.theme)
        .merge(
          SmartTabThemeData(
            height: widget.height,
            borderRadius: widget.borderRadius,
          ),
        );
    final defaults = delegate.defaults(
      SmartTabStyleInput(
        scheme: scheme,
        textStyle: theme.textTheme.labelLarge ?? const TextStyle(),
        overrides: overrides,
        highContrast: highContrast,
      ),
    );
    final labelStyle = defaults.labelStyle!.merge(overrides.labelStyle);
    final tokens = SmartTabTokens(
      defaults
          .merge(overrides)
          .copyWith(
            labelStyle: labelStyle,
            unselectedLabelStyle: labelStyle.merge(
              overrides.unselectedLabelStyle,
            ),
          ),
    );
    if (count == 0) return SizedBox(height: tokens.height);

    final direction = Directionality.of(context);
    final fixedHeight =
        overrides.height != null ||
        context.findAncestorWidgetOfExactType<AppBar>() != null;
    var height = tokens.height;
    if (!fixedHeight) {
      final content = _contentHeight(
        delegate,
        tokens,
        MediaQuery.textScalerOf(context),
      );
      height = math.max(
        height,
        tokens.padding.vertical + tokens.tabPadding.vertical + content,
      );
    }
    // Keeps the page from being painted again for every frame.
    return RepaintBoundary(
      child: SmartTabFrame(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) => _bar(
            constraints: constraints,
            delegate: delegate,
            tokens: tokens,
            direction: direction,
            dark: scheme.brightness == Brightness.dark,
            highContrast: highContrast,
          ),
        ),
      ),
    );
  }

  /// [tokens] with less height: smaller pictures, icons and spaces.
  static SmartTabTokens _shrink(
    SmartTabTokens tokens,
    double size,
    TextDirection direction,
  ) {
    EdgeInsets lower(EdgeInsets insets) =>
        insets.copyWith(top: insets.top * size, bottom: insets.bottom * size);
    return SmartTabTokens(
      tokens.data.copyWith(
        avatarSize: tokens.avatarSize * size,
        nodeSize: tokens.nodeSize * size,
        iconSize: tokens.iconSize * size,
        iconSpacing: tokens.iconSpacing * size,
        padding: lower(tokens.padding.resolve(direction)),
        tabPadding: lower(tokens.tabPadding.resolve(direction)),
      ),
    );
  }

  Widget _bar({
    required BoxConstraints constraints,
    required SmartTabStyleDelegate delegate,
    required SmartTabTokens tokens,
    required TextDirection direction,
    required bool dark,
    required bool highContrast,
  }) {
    final wantedTokens = tokens;
    var padding = tokens.padding.resolve(direction);
    var tabPadding = tokens.tabPadding.resolve(direction);
    var chrome = padding.vertical + tabPadding.vertical;

    double contentFor(TextScaler scaler) =>
        _contentHeight(delegate, tokens, scaler);

    var scaler = MediaQuery.textScalerOf(context);
    var content = contentFor(scaler);
    final height = constraints.maxHeight;
    if (chrome + content > height) {
      final fontSize = tokens.labelStyle.fontSize ?? 14;
      var factor = scaler.scale(fontSize) / fontSize;
      final wanted = scaler;
      while (chrome + content > height && factor > 0.7) {
        factor = math.max(0.7, factor - 0.1);
        scaler = wanted.clamp(maxScaleFactor: factor);
        content = contentFor(scaler);
      }
      // Smaller text was not enough, so everything else gets smaller, too.
      var size = 1.0;
      while (chrome + content > height && size > 0.35) {
        size -= 0.05;
        tokens = _shrink(wantedTokens, size, direction);
        padding = tokens.padding.resolve(direction);
        tabPadding = tokens.tabPadding.resolve(direction);
        chrome = padding.vertical + tabPadding.vertical;
        content = contentFor(scaler);
      }
    }

    final scene = SmartTabScene(
      tabs: widget.tabs,
      tokens: tokens,
      geometry: _geometry,
      motion: _motion,
      engine: _motion.engine,
      dark: dark,
      rtl: direction == TextDirection.rtl,
      highContrast: highContrast,
      contentTop: math.max(0, (height - chrome - content) / 2),
      showProgress: widget.showProgress,
      showIndicator: widget.indicatorBuilder == null,
      indicatorRadius: delegate.indicatorRadius(tokens, direction),
    );
    final material = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    final indicatorBuilder = widget.indicatorBuilder;
    final row = SmartTabRow(
      geometry: _geometry,
      layout: widget.layout ?? delegate.layout,
      viewport: constraints.maxWidth - padding.horizontal,
      spacing: tokens.spacing,
      minTabWidth: math.max(
        tokens.minTabWidth,
        tabPadding.horizontal +
            delegate.minContentWidth(
              tokens,
              SmartTabContentSize(widget.tabs, 0),
            ),
      ),
      maxTabWidth: tokens.maxTabWidth,
      tabWidth: tokens.data.tabWidth,
      contentInset: tabPadding.horizontal,
      textDirection: direction,
      relayout: _motion,
      indicatorRect: indicatorBuilder == null
          ? null
          : () => tokens.indicatorPadding
                .resolve(direction)
                .deflateRect(scene.frame(_geometry.rects).rect),
      children: [
        if (indicatorBuilder != null)
          IgnorePointer(
            child: ExcludeSemantics(
              child: ListenableBuilder(
                listenable: _motion,
                builder: (context, _) => indicatorBuilder(
                  context,
                  SmartIndicatorDetails(
                    position: _motion.position,
                    from: _motion.from,
                    to: _motion.to,
                  ),
                ),
              ),
            ),
          ),
        for (final (i, node) in _nodes.indexed)
          SmartTabItem(
            key: ValueKey(i),
            index: i,
            scene: scene,
            delegate: delegate,
            focusNode: node,
            textScaler: scaler,
            semanticHint: material?.tabLabel(
              tabIndex: i + 1,
              tabCount: widget.tabs.length,
            ),
            builder: widget.tabBuilder,
            onTap: () => _select(i),
          ),
      ],
    );
    final inner = Semantics(
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel,
      child: CustomPaint(painter: _ScenePainter(delegate, scene), child: row),
    );
    _leadingInset = delegate.hasSurface ? 0 : padding.left;
    final scrolling = ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(
        scrollbars: false,
        overscroll: false,
        dragDevices: PointerDeviceKind.values.toSet(),
      ),
      child: SingleChildScrollView(
        controller: _scroll,
        primary: false,
        scrollDirection: Axis.horizontal,
        padding: delegate.hasSurface ? null : padding,
        child: inner,
      ),
    );
    final child = delegate.hasSurface
        ? delegate.surface(
            tokens,
            scene,
            Padding(padding: padding, child: scrolling),
          )
        : delegate.surface(tokens, scene, scrolling);
    return Align(
      alignment: widget.alignment,
      heightFactor: 1,
      widthFactor: constraints.hasBoundedWidth ? null : 1,
      child: SizedBox(
        height: height,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onKeyEvent: _onKey,
          child: child,
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.delegate, this.scene) : super(repaint: scene.motion);

  final SmartTabStyleDelegate delegate;
  final SmartTabScene scene;

  @override
  void paint(Canvas canvas, Size size) => delegate.paint(canvas, scene);

  // A new scene is only made when the bar is built again.
  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => true;
}
