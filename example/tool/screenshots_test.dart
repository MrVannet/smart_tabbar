// Renders the pictures in ../screenshots from the example app.
// Run: flutter test tool/screenshots_test.dart
import 'package:example/main.dart';
import 'package:example/samples.dart';
import 'package:example/screens/home_screen.dart';
import 'package:example/theme/app_theme.dart';
import 'package:example/widgets/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import 'screenshot_support.dart';

const _out = '../screenshots';

/// One style on a small page.
class _Shot extends StatelessWidget {
  const _Shot(this.style);

  final SmartTabStyle style;

  @override
  Widget build(BuildContext context) {
    final bar = Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: SmartTabBar(style: style, tabs: samplesFor(style)),
      ),
    );
    return Scaffold(
      backgroundColor: style == SmartTabStyle.softUI
          ? Theme.of(context).brightness == Brightness.dark
                ? null
                : const Color(0xFFECEEF6)
          : null,
      body: style == SmartTabStyle.liquidGlass
          ? GlassBackdrop(child: bar)
          : bar,
    );
  }
}

/// All styles, light and dark side by side.
class _Overview extends StatelessWidget {
  const _Overview();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final brightness in Brightness.values.reversed)
        Expanded(
          child: Theme(
            data: appTheme(seeds.values.first, brightness, 'Roboto'),
            child: Column(
              children: [
                for (final style in SmartTabStyle.values)
                  Expanded(child: _Shot(style)),
              ],
            ),
          ),
        ),
    ],
  );
}

void main() {
  setUpAll(loadScreenshotFonts);

  for (final style in SmartTabStyle.values) {
    for (final brightness in Brightness.values) {
      testWidgets('${style.name} ${brightness.name}', (tester) async {
        await show(
          tester,
          ShowcaseApp(fontFamily: 'Roboto', home: _Shot(style)),
          const Size(420, 140),
          brightness: brightness,
        );
        await tester.tap(find.text(samplesFor(style)[1].label!));
        await tester.pumpAndSettle();
        final suffix = brightness == Brightness.dark ? '_dark' : '';
        await savePng(tester, '$_out/styles/${style.name}$suffix.png');
        await finish(tester);
      });
    }
  }

  testWidgets('overview', (tester) async {
    await show(
      tester,
      const ShowcaseApp(fontFamily: 'Roboto', home: _Overview()),
      const Size(840, 1690),
      pixelRatio: 1.5,
    );
    await savePng(tester, '$_out/overview.png');
    await finish(tester);
  });

  for (final (name, size, index, brightness) in const [
    ('gallery', Size(390, 844), 0, Brightness.light),
    ('gallery_dark', Size(390, 844), 0, Brightness.dark),
    ('playground', Size(390, 844), 1, Brightness.light),
    ('recipes', Size(390, 844), 2, Brightness.light),
    ('desktop', Size(1280, 860), 0, Brightness.light),
    ('playground_desktop', Size(1280, 860), 1, Brightness.dark),
  ]) {
    testWidgets('app $name', (tester) async {
      await show(
        tester,
        ShowcaseApp(
          fontFamily: 'Roboto',
          home: HomeScreen(initialIndex: index),
        ),
        size,
        pixelRatio: size.width > 1000 ? 1.5 : 2,
        brightness: brightness,
      );
      await savePng(tester, '$_out/app/$name.png');
      await finish(tester);
    });
  }
}
