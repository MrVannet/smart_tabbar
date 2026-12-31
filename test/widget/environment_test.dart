import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoApp, CupertinoThemeData;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';
import 'package:smart_tabbar/src/widgets/smart_tab_item.dart';

import '../helpers.dart';

const three = [
  SmartTab(label: 'One'),
  SmartTab(label: 'Two', enabled: false),
  SmartTab(label: 'Three', badgeCount: 4),
  SmartTab(label: 'Four'),
];

double contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

void main() {
  group('keyboard', () {
    Future<List<int>> start(
      WidgetTester tester, {
      TextDirection direction = TextDirection.ltr,
    }) async {
      final selected = <int>[];
      await tester.pumpWidget(
        app(
          Column(
            children: [
              SmartTabBar(tabs: three, onChanged: selected.add),
              TextButton(onPressed: () {}, child: const Text('Next')),
            ],
          ),
          direction: direction,
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      return selected;
    }

    bool focused(WidgetTester tester, int index) =>
        tester.widget<SmartTabItem>(tabAt(index)).focusNode.hasPrimaryFocus;

    testWidgets('arrows skip disabled tabs and stop at the ends', (
      tester,
    ) async {
      final selected = await start(tester);
      expect(focused(tester, 0), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(focused(tester, 2), isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(selected, [2, 3, 0]);
    });

    testWidgets('arrows follow the reading direction', (tester) async {
      final selected = await start(tester, direction: TextDirection.rtl);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(selected, [2]);
    });

    testWidgets('the bar is one stop for the Tab key', (tester) async {
      await start(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      for (var i = 0; i < 4; i++) {
        expect(focused(tester, i), isFalse);
      }
    });

    testWidgets('enter selects', (tester) async {
      final selected = await start(tester);
      tester.widget<SmartTabItem>(tabAt(3)).focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(selected, [3]);
    });
  });

  group('accessibility', () {
    testWidgets('screen readers know the tabs', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        app(const SmartTabBar(tabs: three, semanticLabel: 'Sections')),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^One'))),
        isSemantics(
          label: 'One\nTab 1 of 4',
          isSelected: true,
          hasSelectedState: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Two'))),
        isSemantics(isEnabled: false, hasTapAction: false),
      );
      expect(find.bySemanticsLabel('Three, 4\nTab 3 of 4'), findsOneWidget);
      expect(find.bySemanticsLabel('Sections'), findsOneWidget);
      tester.semantics.tap(find.semantics.byLabel(RegExp('^Four')));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('^Four'))),
        isSemantics(isSelected: true),
      );
      handle.dispose();
    });

    testWidgets('tabs are large enough and have names', (tester) async {
      final handle = tester.ensureSemantics();
      setSize(tester, const Size(400, 300));
      for (final style in SmartTabStyle.values) {
        await tester.pumpWidget(
          app(
            Center(
              child: SmartTabBar(style: style, tabs: tabsFor(style)),
            ),
          ),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }
      handle.dispose();
    });

    testWidgets('labels are readable in every style', (tester) async {
      for (final style in SmartTabStyle.values) {
        for (final brightness in Brightness.values) {
          for (final color in [null, Colors.amber, const Color(0xFF0B5D3B)]) {
            await tester.pumpWidget(
              app(
                Center(
                  child: SmartTabBar(
                    style: style,
                    theme: SmartTabThemeData(indicatorColor: color),
                    tabs: tabsFor(style),
                  ),
                ),
                brightness: brightness,
              ),
            );
            await tester.pumpAndSettle();
            final tokens = tester.widget<SmartTabItem>(tabAt(0)).scene.tokens;
            final page = Theme.of(tester.element(find.byType(SmartTabBar)))
                .colorScheme
                .surface;
            // Avatars and steps have their labels on the page.
            final own =
                style == SmartTabStyle.avatar ||
                style == SmartTabStyle.connected;
            // Glass depends on what is behind it. This is the plain page.
            var back = own ? page : tokens.backgroundColor;
            if (style == SmartTabStyle.liquidGlass) {
              back = back.withValues(alpha: tokens.glass.opacity);
            }
            back = Color.alphaBlend(back, page);
            final reason = '$style $brightness $color';
            expect(
              contrast(Color.alphaBlend(tokens.unselectedColor, back), back),
              greaterThanOrEqualTo(4.5),
              reason: reason,
            );
            // With a colour chosen by the developer, only the styles that put
            // the label on that colour can promise contrast.
            final filled = const {
              SmartTabStyle.floatingPill,
              SmartTabStyle.materialExpressive,
              SmartTabStyle.scrollableChips,
              SmartTabStyle.segmentedButton,
              SmartTabStyle.card,
            }.contains(style);
            if (filled) {
              expect(
                contrast(tokens.selectedColor, tokens.indicatorColor),
                greaterThanOrEqualTo(4.5),
                reason: reason,
              );
            } else if (style == SmartTabStyle.gradient) {
              for (final c in tokens.gradientColors) {
                expect(
                  contrast(tokens.selectedColor, c),
                  greaterThanOrEqualTo(4.5),
                );
              }
            } else if (color == null) {
              expect(
                contrast(tokens.selectedColor, back),
                greaterThanOrEqualTo(4.5),
                reason: reason,
              );
            }
          }
        }
      }
    });

    testWidgets('high contrast makes the glass solid', (tester) async {
      await tester.pumpWidget(
        app(const SmartTabBar(tabs: three), highContrast: true),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('themes', () {
    SmartTabThemeData used(WidgetTester tester) =>
        tester.widget<SmartTabItem>(tabAt(0)).scene.tokens.data;

    testWidgets('the nearest value wins', (tester) async {
      Widget bar({SmartTabThemeData? theme, double? height}) => app(
        SmartTabTheme(
          data: const SmartTabThemeData(iconSize: 30, spacing: 3),
          child: Center(
            child: SmartTabBar(
              style: SmartTabStyle.outlined,
              tabs: three,
              theme: theme,
              height: height,
            ),
          ),
        ),
        extension: const SmartTabThemeData(iconSize: 10, borderWidth: 7),
      );
      await tester.pumpWidget(bar());
      expect(used(tester).borderWidth, 7);
      expect(used(tester).iconSize, 30);
      expect(used(tester).spacing, 3);
      await tester.pumpWidget(
        bar(
          theme: const SmartTabThemeData(
            spacing: 5,
            height: 50,
            labelStyle: TextStyle(fontSize: 11),
          ),
          height: 70,
        ),
      );
      await tester.pumpAndSettle();
      expect(used(tester).spacing, 5);
      expect(used(tester).height, 70);
      expect(used(tester).labelStyle!.fontSize, 11);
      expect(used(tester).labelStyle!.fontWeight, FontWeight.w600);
    });

    testWidgets('light and dark have their own colours', (tester) async {
      for (final style in SmartTabStyle.values) {
        final colors = <Color?>{};
        for (final brightness in Brightness.values) {
          await tester.pumpWidget(
            app(
              SmartTabBar(style: style, tabs: tabsFor(style)),
              brightness: brightness,
            ),
          );
          await tester.pumpAndSettle();
          colors.add(used(tester).unselectedColor);
        }
        expect(colors, hasLength(2), reason: '$style');
      }
    });

    testWidgets('glass can blur or not', (tester) async {
      Widget bar(SmartGlassConfig glass) => app(
        SmartTabBar(
          tabs: three,
          theme: SmartTabThemeData(glass: glass),
        ),
      );
      await tester.pumpWidget(bar(const SmartGlassConfig()));
      expect(find.byType(BackdropFilter), findsOneWidget);
      await tester.pumpWidget(
        bar(const SmartGlassConfig(quality: SmartGlassQuality.low)),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('every shape of the indicator can be painted', (tester) async {
      for (final style in SmartTabStyle.values) {
        for (final shape in SmartIndicatorShape.values) {
          await tester.pumpWidget(
            app(
              SmartTabBar(
                style: style,
                tabs: tabsFor(style),
                theme: SmartTabThemeData(
                  indicatorShape: shape,
                  indicatorPosition: SmartIndicatorPosition.top,
                  indicatorWidth: 20,
                  avatarShape: SmartAvatarShape.square,
                  iconPosition: SmartTabIconPosition.end,
                  tabWidth: 90,
                ),
              ),
            ),
          );
          await tester.tap(tabAt(1));
          await tester.pumpAndSettle();
        }
      }
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('works in a Cupertino app', (tester) async {
    const color = Color(0xFF0B5D3B);
    await tester.pumpWidget(
      const CupertinoApp(
        theme: CupertinoThemeData(
          primaryColor: color,
          brightness: Brightness.dark,
        ),
        home: Center(
          child: SmartTabBar(style: SmartTabStyle.floatingPill, tabs: three),
        ),
      ),
    );
    await tester.tap(find.text('Three'));
    await tester.pumpAndSettle();
    final scene = tester.widget<SmartTabItem>(tabAt(0)).scene;
    expect(scene.tokens.indicatorColor, color);
    expect(scene.dark, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('works without any app around it', (tester) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: SmartTabBar(tabs: three)),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a mouse can hover and scroll', (tester) async {
    setSize(tester, const Size(300, 300));
    await tester.pumpWidget(
      app(
        SmartTabBar(
          style: SmartTabStyle.scrollableChips,
          tabs: [for (var i = 0; i < 12; i++) SmartTab(label: 'Tab no. $i')],
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(tabAt(1)));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(tabAt(0)).dx;
    await tester.drag(
      find.byType(SmartTabBar),
      const Offset(-100, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(tabAt(0)).dx, lessThan(before));
  });
}
