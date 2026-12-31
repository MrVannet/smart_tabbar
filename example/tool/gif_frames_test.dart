// Renders the frames of the GIFs in ../screenshots from the example app.
// Run: flutter test tool/gif_frames_test.dart
// Then, on macOS: sh tool/make_gifs.sh
import 'dart:io';

import 'package:example/main.dart';
import 'package:example/samples.dart';
import 'package:example/widgets/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import 'screenshot_support.dart';

const _root = 'build/gif_frames';

void main() {
  setUpAll(loadScreenshotFonts);

  Future<void> record(
    WidgetTester tester,
    String name,
    SmartTabStyle style, {
    SmartTabAnimation? animation,
    required List<int> way,
  }) async {
    final folder = Directory('$_root/$name');
    if (folder.existsSync()) folder.deleteSync(recursive: true);
    final tabs = samplesFor(style);
    final controller = TabController(length: tabs.length, vsync: tester);
    addTearDown(controller.dispose);
    final bar = Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: SmartTabBar(
          controller: controller,
          style: style,
          animation: animation,
          tabs: tabs,
        ),
      ),
    );
    await show(
      tester,
      ShowcaseApp(
        fontFamily: 'Roboto',
        home: Scaffold(
          backgroundColor: style == SmartTabStyle.softUI
              ? const Color(0xFFECEEF6)
              : null,
          body: style == SmartTabStyle.liquidGlass
              ? GlassBackdrop(child: bar)
              : bar,
        ),
      ),
      const Size(400, 130),
      pixelRatio: 1,
    );
    var frame = 0;
    for (final index in way) {
      controller.animateTo(index);
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        final file = '${'${frame++}'.padLeft(4, '0')}.png';
        await savePng(tester, '${folder.path}/$file');
      }
    }
    await tester.pumpAndSettle();
    await finish(tester);
  }

  for (final style in SmartTabStyle.values) {
    testWidgets('style ${style.name}', (tester) async {
      final last = samplesFor(style).length - 1;
      await record(
        tester,
        'styles/${style.name}',
        style,
        way: [1, last, last - 1, 0],
      );
    });
  }

  for (final animation in SmartTabAnimation.values.skip(1)) {
    testWidgets('animation ${animation.name}', (tester) async {
      await record(
        tester,
        'animations/${animation.name}',
        SmartTabStyle.floatingPill,
        animation: animation,
        way: [1, 2, 0],
      );
    });
  }
}
