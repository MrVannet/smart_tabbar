import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/smart_tab_engine.dart';

/// Follows a [TabController] and moves the selection between the tabs.
///
/// While a finger drags the pages, the selection stays with the finger. After a
/// tap or a call to the controller, it moves by itself. It never changes or
/// disposes the [TabController].
class SmartTabMotionController extends ChangeNotifier {
  /// Creates a controller for one bar.
  SmartTabMotionController({
    required TickerProvider vsync,
    required this.engine,
    required this.onIndexChanged,
    required this.onSettled,
  }) : _position = AnimationController.unbounded(vsync: vsync),
       _pulse = AnimationController(vsync: vsync, value: 1) {
    _position.addListener(notifyListeners);
    _pulse.addListener(notifyListeners);
  }

  /// The rules of the movement.
  SmartTabEngine engine;

  /// Called when another tab is selected, in any way.
  final ValueChanged<int> onIndexChanged;

  /// Called when the pages rest on a tab after a drag or a jump.
  final ValueChanged<int> onSettled;

  final AnimationController _position;
  final AnimationController _pulse;
  TabController? _tabs;
  Animation<double>? _tabsAnimation;
  int _index = 0;
  bool _driving = false;
  double _from = 0;
  double _to = 0;
  Map<int, double> _startProgress = const {};

  /// Where the indicator is. 1.5 is in the middle between tab 1 and tab 2.
  double get position => _position.value;

  /// Where the current way starts.
  double get from => _from;

  /// Where the current way ends.
  double get to => _to;

  /// Runs from 0 to 1 after each selection.
  double get pulse => _pulse.value;

  /// The tab that is selected or about to be.
  int get target => _driving ? _to.round() : position.round();

  /// Starts to follow [tabs].
  void attach(TabController tabs) {
    if (identical(tabs, _tabs)) return;
    detach();
    _tabs = tabs..addListener(_onTabs);
    _tabsAnimation = tabs.animation?..addListener(_onDrag);
    _index = tabs.index;
    _jump(_index.toDouble());
  }

  /// Stops following. Works after the [TabController] was disposed, too.
  void detach() {
    _tabs?.removeListener(_onTabs);
    // A DefaultTabController passes its animation on to its next controller, so
    // the old controller no longer knows it.
    _tabsAnimation?.removeListener(_onDrag);
    _tabs = null;
    _tabsAnimation = null;
  }

  void _onTabs() {
    final tabs = _tabs!;
    final index = tabs.index;
    final changed = index != _index;
    if (changed) {
      _index = index;
      _startPulse();
    }
    if ((tabs.indexIsChanging || tabs.offset == 0) &&
        (_driving ? _to != index : position != index)) {
      _drive(index.toDouble());
    }
    if (changed) onIndexChanged(index);
    _checkSettled();
  }

  void _onDrag() {
    final tabs = _tabs;
    if (tabs == null || tabs.indexIsChanging) return;
    final value = _tabsAnimation!.value;
    if (value == tabs.index && _driving) return;
    _driving = false;
    _from = value.floorToDouble();
    _to = value.ceilToDouble();
    _position.value = engine.follow(value);
    _checkSettled();
  }

  void _checkSettled() {
    final tabs = _tabs;
    if (tabs != null && !tabs.indexIsChanging && tabs.offset == 0) {
      onSettled(tabs.index);
    }
  }

  void _jump(double target) {
    _driving = false;
    _from = _to = target;
    _position.value = target;
    _pulse.value = 1;
  }

  void _startPulse() {
    if (engine.isStill) return;
    _pulse
      ..duration = engine.motion.duration * 1.8
      ..forward(from: 0);
  }

  void _drive(double target) {
    if (engine.isStill) {
      _jump(target);
      return;
    }
    final velocity = _position.isAnimating ? _position.velocity : 0.0;
    _startProgress = {
      for (var i = 0; i < _tabs!.length; i++)
        if (progressOf(i) case final p when p > 0) i: p,
    };
    _from = position;
    _to = target;
    _driving = true;
    final TickerFuture done;
    if (engine.spring case final spring?) {
      done = _position.animateWith(
        SpringSimulation(spring, position, target, velocity, snapToEnd: true),
      );
    } else {
      done = _position.animateTo(
        target,
        duration: engine.motion.duration,
        curve: engine.curve,
      );
    }
    done.whenCompleteOrCancel(() {
      if (_driving && !_position.isAnimating && _to == target) {
        _driving = false;
        _from = _to;
      }
    });
  }

  /// How far the tab at [index] is selected, from 0 to 1.
  double progressOf(int index) {
    if (_driving && engine.isInPlace) {
      final travel = ((position - _from) / (_to - _from)).clamp(0.0, 1.0);
      final start = _startProgress[index] ?? 0;
      return start + ((index == _to ? 1 : 0) - start) * travel;
    }
    // A spring that swings past its tab does not deselect it.
    final reached = _driving
        ? (_from < _to
              ? position.clamp(double.negativeInfinity, _to)
              : position.clamp(_to, double.infinity))
        : position;
    return (1 - (reached - index).abs()).clamp(0.0, 1.0);
  }

  @override
  void dispose() {
    detach();
    _driving = false;
    _position.dispose();
    _pulse.dispose();
    super.dispose();
  }
}
