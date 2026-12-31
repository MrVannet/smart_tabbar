import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';

/// Turns the blur of `SmartGlassQuality.auto` off on devices that draw too
/// slowly.
///
/// It looks at how long the raster thread needs for each frame. When more than
/// half of the last 60 frames took longer than [budget], the value becomes
/// false. It stays false until the app restarts, so that the glass does not
/// flicker.
class GlassQualityMonitor extends ValueNotifier<bool> {
  /// Creates a monitor. Bars share [instance].
  GlassQualityMonitor({this.budget = const Duration(milliseconds: 18)})
    : super(true);

  /// The monitor that every bar shares.
  static final GlassQualityMonitor instance = GlassQualityMonitor();

  /// The longest raster time of a frame that counts as smooth.
  final Duration budget;

  static const _window = 60;
  final List<bool> _slow = [];
  int _users = 0;

  /// Starts measuring for one more bar.
  void acquire() {
    if (_users++ == 0) SchedulerBinding.instance.addTimingsCallback(_onTimings);
  }

  /// Stops measuring for one bar.
  void release() {
    if (--_users == 0) {
      SchedulerBinding.instance.removeTimingsCallback(_onTimings);
    }
  }

  void _onTimings(List<FrameTiming> timings) {
    for (final timing in timings) {
      addRasterTime(timing.rasterDuration);
    }
  }

  /// Counts one frame.
  @visibleForTesting
  void addRasterTime(Duration time) {
    if (!value) return;
    _slow.add(time > budget);
    if (_slow.length > _window) _slow.removeAt(0);
    if (_slow.length == _window &&
        _slow.where((slow) => slow).length > _window / 2) {
      value = false;
    }
  }
}
