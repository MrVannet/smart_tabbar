// Compiles the Dart code in the README and in the guides.
// Run: flutter test tool/check_docs_test.dart
//
// Blocks after an HTML comment are skipped.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _prelude = '''
import 'package:smart_tabbar/smart_tabbar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart' show TestVSync;

const tabs = <SmartTab>[];
const page = SizedBox();
final tabController = TabController(length: 3, vsync: const TestVSync());
''';

void main() {
  test('the code in the guides compiles', () {
    final folder = Directory('test/docs_check')..createSync();
    var count = 0;
    var skipped = 0;
    try {
      File('${folder.path}/prelude.dart').writeAsStringSync(_prelude);
      final imports = _prelude
          .split('\n')
          .where((line) => line.startsWith('import'))
          .join('\n');
      for (final guide in [
        File('../README.md'),
        for (final file in Directory('../docs').listSync())
          if (file.path.endsWith('.md')) File(file.path),
      ]) {
        for (final block in RegExp(
          r'(<!--[^>]*-->\n)?```dart\n(.*?)```',
          dotAll: true,
        ).allMatches(guide.readAsStringSync())) {
          if (block[1] != null) {
            skipped++;
            continue;
          }
          final code = block[2]!;
          final isTopLevel = RegExp(
            r'^(import|class|void main)',
            multiLine: true,
          ).hasMatch(code);
          final isWidget =
              !isTopLevel &&
              RegExp(r'^[A-Z]\w+(<[^>]+>)?(\.\w+)?\(').hasMatch(code);
          final body = isTopLevel
              ? code.replaceAll(RegExp('^import.*\n', multiLine: true), '')
              : isWidget
              ? 'Object block(BuildContext context) => $code;'
              : 'void block(BuildContext context) {\n$code\n}';
          File('${folder.path}/block_${count++}.dart').writeAsStringSync('''
// ${guide.path}
$imports
import 'prelude.dart';
$body
''');
        }
      }
      final result = Process.runSync('dart', ['analyze', folder.path]);
      final output = '${result.stdout}';
      final errors = output.split('\n').where((l) => l.contains('error -'));
      expect(errors, isEmpty);
      expect(output, contains('Analyzing'));
      expect(count, greaterThan(7));
    } finally {
      folder.deleteSync(recursive: true);
    }
    // ignore: avoid_print
    print('$count blocks compile, $skipped skipped');
  });
}
