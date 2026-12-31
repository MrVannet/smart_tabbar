import 'package:example/main.dart';
import 'package:example/screens/style_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

// Measures build and raster times of the selection animation of each style.
// Run: flutter drive --profile --driver test_driver/performance_driver.dart \
//   --target integration_test/performance_test.dart -d <device>
// Add --dart-define=STYLES=avatar,card to measure only some styles.
// Keep the window visible: desktops slow down windows that are covered.
const _styles = String.fromEnvironment('STYLES');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized()
    ..framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  for (final style in SmartTabStyle.values) {
    if (_styles.isNotEmpty && !_styles.split(',').contains(style.name)) {
      continue;
    }
    testWidgets('performance ${style.name}', (tester) async {
      await tester.pumpWidget(
        ShowcaseApp(
          key: UniqueKey(),
          home: StyleScreen(style: style),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 700));
      final controller = DefaultTabController.of(
        tester.element(find.byType(SmartTabBar)),
      );
      await binding.watchPerformance(() async {
        for (final index in [2, 0, 1, 2, 0]) {
          controller.animateTo(index);
          await Future<void>.delayed(const Duration(milliseconds: 550));
        }
      }, reportKey: style.name);
    });
  }
}
