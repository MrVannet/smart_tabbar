// Renders ../screenshots/liquid_glass.png, the small square picture in the
// search results of pub.dev.
// Run: flutter test tool/listing_picture_test.dart
import 'package:example/theme/app_theme.dart';
import 'package:example/widgets/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import 'screenshot_support.dart';

Widget _half(Brightness brightness) => Expanded(
  child: Theme(
    data: appTheme(seeds.values.first, brightness, 'Roboto'),
    child: const DefaultTabController(
      length: 3,
      initialIndex: 1,
      child: GlassBackdrop(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: SmartTabBar(
              theme: SmartTabThemeData(
                tabPadding: EdgeInsets.symmetric(horizontal: 12),
                labelStyle: TextStyle(fontSize: 15),
              ),
              tabs: [
                SmartTab(label: 'Home'),
                SmartTab(label: 'Chat', badgeCount: 3),
                SmartTab(label: 'Info'),
              ],
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('listing picture', (tester) async {
    await show(
      tester,
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Material(
          child: Column(
            children: [_half(Brightness.light), _half(Brightness.dark)],
          ),
        ),
      ),
      const Size.square(240),
      pixelRatio: 4,
    );
    await savePng(tester, '../screenshots/liquid_glass.png');
    await finish(tester);
  });
}
