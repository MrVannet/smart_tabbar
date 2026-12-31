import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver.dart';

/// Writes one line per style to build/performance.md.
Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    final lines = [
      '| Style | Frames | Build avg / 90% / worst | Raster avg / 90% / worst |',
      '| --- | ---: | ---: | ---: |',
    ];
    data!.forEach((name, value) {
      if (value is! Map || !value.containsKey('frame_count')) return;
      // Five selections of 550 ms give about 165 frames at 60 Hz.
      if ((value['frame_count'] as num) < 100) {
        lines.add(
          '| $name | ${value['frame_count']} | not valid: window '
          'covered or throttled | |',
        );
        return;
      }
      String ms(String key) => (value[key] as num).toStringAsFixed(1);
      String three(String kind) =>
          '${ms('average_frame_${kind}_time_millis')} / '
          '${ms('90th_percentile_frame_${kind}_time_millis')} / '
          '${ms('worst_frame_${kind}_time_millis')}';
      lines.add(
        '| $name | ${value['frame_count']} | ${three('build')} '
        '| ${three('rasterizer')} |',
      );
    });
    await File('build/performance.md').writeAsString(lines.join('\n'));
    await File('build/performance.json').writeAsString(jsonEncode(data));
  },
);
