import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Loads the fonts in ../test/fonts, so images do not depend on the machine.
Future<void> loadScreenshotFonts() async {
  final files = Directory('../test/fonts')
      .listSync()
      .whereType<File>()
      .where((file) => RegExp(r'\.(ttf|otf)$').hasMatch(file.path));
  for (final (family, prefix) in [
    ('Roboto', 'Roboto'),
    ('monospace', 'Roboto'),
    ('CupertinoSystemText', 'Roboto'),
    ('.SF UI Text', 'Roboto'),
    ('NotoSansKhmer', 'NotoSansKhmer'),
    ('MaterialIcons', 'MaterialIcons'),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      if (file.uri.pathSegments.last.startsWith(prefix)) {
        loader.addFont(
          Future.value(ByteData.sublistView(file.readAsBytesSync())),
        );
      }
    }
    await loader.load();
  }
}

/// Shows [app] on a screen with [size].
Future<void> show(
  WidgetTester tester,
  Widget app,
  Size size, {
  double pixelRatio = 2,
  Brightness brightness = Brightness.light,
}) async {
  debugDisableShadows = false;
  tester.view
    ..devicePixelRatio = pixelRatio
    ..physicalSize = size * pixelRatio;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

/// Writes the whole screen to [path].
Future<void> savePng(WidgetTester tester, String path) =>
    tester.runAsync(() async {
      final image = await captureImage(
        tester.element(find.byType(MaterialApp).first),
      );
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File(path)
        ..createSync(recursive: true)
        ..writeAsBytesSync(data!.buffer.asUint8List());
      image.dispose();
    });

/// Ends the test without pending timers.
Future<void> finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  debugDisableShadows = true;
}
