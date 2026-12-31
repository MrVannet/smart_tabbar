import 'package:example/main.dart';
import 'package:example/samples.dart';
import 'package:example/screens/style_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

// Run: flutter test integration_test/app_test.dart -d <device>
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('goes through the app', (tester) async {
    await tester.pumpWidget(const ShowcaseApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open Liquid Glass'));
    await tester.pumpAndSettle();
    expect(find.text('Swipe to the side'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    for (final page in ['Playground', 'Recipes', 'Gallery']) {
      await tester.tap(find.text(page));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('taps and swipes stay together in every style', (tester) async {
    for (final style in SmartTabStyle.values) {
      await tester.pumpWidget(
        ShowcaseApp(
          key: UniqueKey(),
          home: StyleScreen(style: style),
        ),
      );
      await tester.pumpAndSettle();
      final controller = DefaultTabController.of(
        tester.element(find.byType(SmartTabBar)),
      );
      await tester.tap(find.text(samplesFor(style)[1].label!).first);
      await tester.pumpAndSettle();
      expect(controller.index, 1, reason: '$style');
      await tester.fling(find.byType(TabBarView), const Offset(-300, 0), 1200);
      await tester.pumpAndSettle();
      expect(controller.index, 2, reason: '$style');
    }
  });
}
