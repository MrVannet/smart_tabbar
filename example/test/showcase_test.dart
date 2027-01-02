import 'package:example/main.dart';
import 'package:example/samples.dart';
import 'package:example/screens/liquid_glass_screen.dart';
import 'package:example/screens/style_screen.dart';
import 'package:example/widgets/code_generator.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

void main() {
  void setSize(WidgetTester tester, Size size) {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = size;
    addTearDown(tester.view.reset);
  }

  for (final size in const [Size(320, 640), Size(800, 1100), Size(1400, 900)]) {
    testWidgets('every page fits on ${size.width.round()}', (tester) async {
      setSize(tester, size);
      await tester.pumpWidget(const ShowcaseApp());
      for (final page in ['Playground', 'Recipes', 'Gallery']) {
        await tester.tap(find.text(page));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every style has a page with every animation', (tester) async {
    setSize(tester, const Size(800, 1400));
    for (final style in SmartTabStyle.values) {
      await tester.pumpWidget(
        ShowcaseApp(
          key: UniqueKey(),
          home: StyleScreen(style: style),
        ),
      );
      await tester.tap(find.text('elastic'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(samplesFor(style)[1].label!).first);
      await tester.pumpAndSettle();
      expect(find.textContaining('SmartTabAnimation.elastic'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the theme can be changed', (tester) async {
    await tester.pumpWidget(const ShowcaseApp());
    Brightness brightness() =>
        Theme.of(tester.element(find.text('Gallery'))).brightness;
    expect(brightness(), Brightness.light);
    await tester.tap(find.byTooltip('Dark mode'));
    await tester.pumpAndSettle();
    expect(brightness(), Brightness.dark);
  });

  testWidgets('the playground changes and copies the code', (tester) async {
    setSize(tester, const Size(1200, 1400));
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await tester.pumpWidget(const ShowcaseApp());
    await tester.tap(find.text('Playground'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liquid Glass').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Card').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Teal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(copied, contains('SmartTabStyle.card'));
    expect(copied, contains('Color(0xFF0F766E)'));
    expect(find.text('Code copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });

  test('the code has only what was changed', () {
    expect(const BarConfig().code, isNot(contains('motion')));
    final code = const BarConfig()
        .copyWith(durationMs: 500, blur: 10, radius: () => 12)
        .code;
    expect(code, contains('Duration(milliseconds: 500)'));
    expect(code, contains('SmartGlassConfig(\n      blur: 10,'));
    expect(code, contains('borderRadius: 12,'));
    expect(code, contains('blur: 10,'));
  });

  testWidgets('tabs can be added and removed', (tester) async {
    setSize(tester, const Size(1200, 1400));
    await tester.pumpWidget(const ShowcaseApp());
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add a tab'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('File 4'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove a tab'));
    await tester.pumpAndSettle();
    expect(find.text('File 4'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Liquid Glass screen opens from the recipes', (tester) async {
    setSize(tester, const Size(390, 844));
    await tester.pumpWidget(const ShowcaseApp());
    await tester.tap(find.text('Recipes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open the screen'));
    await tester.pumpAndSettle();
    expect(find.byType(LiquidGlassScreen), findsOneWidget);
  });

  testWidgets('orders and settings change the Liquid Glass bar', (
    tester,
  ) async {
    setSize(tester, const Size(390, 844));
    await tester.pumpWidget(const ShowcaseApp(home: LiquidGlassScreen()));
    int? badge() =>
        tester.widget<SmartTabBar>(find.byType(SmartTabBar)).tabs[1].badgeCount;
    Future<void> tap(Finder finder) async {
      await tester.tap(finder);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Order'));
    await tap(find.text('See the drinks'));
    await tap(find.byTooltip('Order Iced latte'));
    await tap(find.byTooltip('Order Green tea'));
    expect(badge(), 2);

    await tap(find.text('Order'));
    await tap(find.byTooltip('Cancel order 1'));
    expect(badge(), 1);
    expect(find.text('Green tea'), findsOneWidget);
    expect(find.text('Iced latte'), findsNothing);

    await tester.fling(find.byType(TabBarView), const Offset(-300, 0), 1200);
    await tester.pumpAndSettle();
    await tap(find.text('Order count'));
    expect(badge(), isNull);
    await tap(find.text('Dark mode'));
    expect(
      Theme.of(tester.element(find.text('Dark mode'))).brightness,
      Brightness.dark,
    );
    await tap(find.text('Teal'));
    expect(tester.takeException(), isNull);
  });

  for (final size in const [Size(320, 568), Size(844, 390), Size(1400, 900)]) {
    testWidgets('the Liquid Glass screen fits on $size with large text', (
      tester,
    ) async {
      setSize(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (var index = 0; index < 3; index++) {
        await tester.pumpWidget(
          ShowcaseApp(
            key: UniqueKey(),
            home: LiquidGlassScreen(initialIndex: index),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    });
  }
}
