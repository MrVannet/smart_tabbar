import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'golden/tolerant_comparator.dart';

/// Loads real fonts, so that layouts are tested with realistic text sizes and
/// goldens do not depend on the fonts of the machine.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<ByteData> read(String name) async =>
      ByteData.sublistView(await File('test/fonts/$name').readAsBytes());
  for (final family in ['Roboto', '.SF UI Text', 'CupertinoSystemText']) {
    await (FontLoader(family)
          ..addFont(read('Roboto-Regular.ttf'))
          ..addFont(read('Roboto-Medium.ttf'))
          ..addFont(read('Roboto-Bold.ttf')))
        .load();
  }
  await (FontLoader(
    'NotoSansKhmer',
  )..addFont(read('NotoSansKhmer.ttf'))).load();
  await (FontLoader(
    'MaterialIcons',
  )..addFont(read('MaterialIcons-Regular.otf'))).load();
  if (goldenFileComparator case final LocalFileComparator local) {
    goldenFileComparator = TolerantComparator(
      local.basedir.resolve('golden_test.dart'),
    );
  }
  await testMain();
}
