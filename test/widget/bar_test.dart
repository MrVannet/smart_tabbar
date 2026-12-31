import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';
import 'package:smart_tabbar/src/widgets/smart_tab_item.dart';

import '../helpers.dart';

const three = [
  SmartTab(label: 'One'),
  SmartTab(label: 'Two'),
  SmartTab(label: 'Three'),
];

Widget pages(int count) => Expanded(
  child: TabBarView(
    children: [for (var i = 0; i < count; i++) Center(child: Text('Page $i'))],
  ),
);

void main() {
  for (final style in SmartTabStyle.values) {
    testWidgets('${style.name}: shows, selects and settles', (tester) async {
      final tabs = tabsFor(style);
      final selected = <int>[];
      await tester.pumpWidget(
        app(
          Center(
            child: SmartTabBar(
              style: style,
              tabs: tabs,
              onChanged: selected.add,
            ),
          ),
        ),
      );
      for (final i in [1, 2, 0]) {
        await tester.tap(tabAt(i));
        await tester.pumpAndSettle();
      }
      expect(selected, [1, 2, 0]);
      expect(tester.takeException(), isNull);
    });
  }

  group('controller', () {
    testWidgets('without one, the bar keeps the selection', (tester) async {
      final selected = <int>[];
      final tapped = <int>[];
      await tester.pumpWidget(
        app(
          SmartTabBar(tabs: three, onChanged: selected.add, onTap: tapped.add),
        ),
      );
      await tester.tap(find.text('Three'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Three'));
      await tester.pumpAndSettle();
      expect(selected, [2]);
      expect(tapped, [2, 2]);
    });

    testWidgets('follows and drives a given controller', (tester) async {
      final controller = TabController(
        length: 3,
        initialIndex: 1,
        vsync: tester,
      );
      addTearDown(controller.dispose);
      final selected = <int>[];
      await tester.pumpWidget(
        app(
          SmartTabBar(
            controller: controller,
            tabs: three,
            onChanged: selected.add,
          ),
        ),
      );
      expect(selected, isEmpty);
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      expect(controller.index, 0);
      controller.animateTo(2);
      await tester.pumpAndSettle();
      controller.index = 1;
      await tester.pumpAndSettle();
      expect(selected, [0, 2, 1]);
    });

    testWidgets('never disposes a given controller', (tester) async {
      final controller = TabController(length: 3, vsync: tester);
      await tester.pumpWidget(
        app(SmartTabBar(controller: controller, tabs: three)),
      );
      await tester.pumpWidget(app(const SizedBox()));
      // Would throw after dispose.
      controller
        ..addListener(() {})
        ..index = 1
        ..dispose();
    });

    testWidgets('survives being removed during an animation', (tester) async {
      await tester.pumpWidget(app(const SmartTabBar(tabs: three)));
      await tester.tap(find.text('Three'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpWidget(app(const SizedBox()));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('can be replaced', (tester) async {
      final a = TabController(length: 3, vsync: tester);
      final b = TabController(length: 3, initialIndex: 2, vsync: tester);
      addTearDown(a.dispose);
      addTearDown(b.dispose);
      final selected = <int>[];
      Widget bar(TabController? controller) => app(
        SmartTabBar(
          controller: controller,
          tabs: three,
          onChanged: selected.add,
        ),
      );
      await tester.pumpWidget(bar(a));
      await tester.pumpWidget(bar(b));
      a.index = 1;
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
      b.index = 0;
      await tester.pumpAndSettle();
      expect(selected, [0]);
      await tester.pumpWidget(bar(null));
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(selected, [0, 1]);
      expect(b.index, 0);
    });

    testWidgets('explains a wrong length', (tester) async {
      await tester.pumpWidget(
        app(
          const DefaultTabController(
            length: 2,
            child: SmartTabBar(tabs: three),
          ),
        ),
      );
      expect(
        tester.takeException().toString(),
        allOf(contains('3 tabs'), contains('length of 2')),
      );
    });
  });

  group('TabBarView', () {
    Widget page(List<SmartTab> tabs, {ValueChanged<int>? onChanged}) => app(
      DefaultTabController(
        length: tabs.length,
        child: Column(
          children: [
            SmartTabBar(
              style: SmartTabStyle.floatingPill,
              tabs: tabs,
              onChanged: onChanged,
            ),
            pages(tabs.length),
          ],
        ),
      ),
    );

    testWidgets('a tap changes the page', (tester) async {
      await tester.pumpWidget(page(three));
      await tester.tap(find.text('Three'));
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsOneWidget);
    });

    testWidgets('the selection follows the finger', (tester) async {
      final selected = <int>[];
      await tester.pumpWidget(page(three, onChanged: selected.add));
      double progress(int i) {
        double? value;
        final bar = tester.widget<SmartTabItem>(tabAt(i));
        value = bar.scene.motion.progressOf(i);
        return value;
      }

      final gesture = await tester.startGesture(const Offset(600, 400));
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveBy(const Offset(-400, 0));
      await tester.pump();
      expect(progress(0), closeTo(0.5, 0.06));
      expect(progress(1), closeTo(0.5, 0.06));
      await gesture.moveBy(const Offset(-200, 0));
      await tester.pump();
      expect(progress(1), greaterThan(0.7));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(selected, [1]);
      expect(progress(1), 1);
      expect(find.text('Page 1'), findsOneWidget);
    });

    testWidgets('a swipe goes on past a disabled tab', (tester) async {
      final selected = <int>[];
      await tester.pumpWidget(
        page([
          three[0],
          three[1].copyWith(enabled: false),
          three[2],
        ], onChanged: selected.add),
      );
      await tester.fling(find.byType(TabBarView), const Offset(-300, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Page 2'), findsOneWidget);
      expect(selected.last, 2);
      await tester.fling(find.byType(TabBarView), const Offset(300, 0), 1500);
      await tester.pumpAndSettle();
      expect(find.text('Page 0'), findsOneWidget);
    });

    testWidgets('tabs can be added and removed', (tester) async {
      await tester.pumpWidget(page(three));
      await tester.tap(find.text('Three'));
      await tester.pumpAndSettle();
      await tester.pumpWidget(page(three.sublist(0, 2)));
      await tester.pumpAndSettle();
      expect(find.text('Page 1'), findsOneWidget);
      await tester.pumpWidget(page([...three, const SmartTab(label: 'Four')]));
      await tester.tap(find.text('Four'));
      await tester.pumpAndSettle();
      expect(find.text('Page 3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('tabs can change during an animation', (tester) async {
    await tester.pumpWidget(app(const SmartTabBar(tabs: three)));
    await tester.tap(find.text('Three'));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpWidget(
      app(const SmartTabBar(tabs: [SmartTab(label: 'A')])),
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(const SmartTabBar(tabs: [])));
    await tester.pumpWidget(app(const SmartTabBar(tabs: three)));
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a disabled tab does not react', (tester) async {
    final selected = <int>[];
    final tapped = <int>[];
    await tester.pumpWidget(
      app(
        SmartTabBar(
          tabs: [three[0], three[1].copyWith(enabled: false), three[2]],
          onChanged: selected.add,
          onTap: tapped.add,
        ),
      ),
    );
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(selected, isEmpty);
    expect(tapped, isEmpty);
  });

  group('animation', () {
    for (final animation in SmartTabAnimation.values) {
      testWidgets('${animation.name} can be interrupted', (tester) async {
        await tester.pumpWidget(
          app(
            SmartTabBar(
              style: SmartTabStyle.floatingPill,
              animation: animation,
              motion: const SmartTabMotion(intensity: 2),
              tabs: three,
            ),
          ),
        );
        await tester.tap(find.text('Three'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 90));
        await tester.tap(find.text('One'));
        await tester.pump();
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        await tester.tap(find.text('Two'));
        await tester.pumpAndSettle();
        final motion = tester.widget<SmartTabItem>(tabAt(0)).scene.motion;
        expect(motion.position, 1);
        expect([for (var i = 0; i < 3; i++) motion.progressOf(i)], [0, 1, 0]);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('uses the duration', (tester) async {
      await tester.pumpWidget(
        app(
          const SmartTabBar(
            tabs: three,
            animation: SmartTabAnimation.slide,
            motion: SmartTabMotion(
              duration: Duration(seconds: 2),
              curve: Curves.linear,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Two'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final motion = tester.widget<SmartTabItem>(tabAt(0)).scene.motion;
      expect(motion.position, closeTo(0.5, 0.01));
      await tester.pumpAndSettle();
    });

    testWidgets('respects reduced motion', (tester) async {
      await tester.pumpWidget(
        app(const SmartTabBar(tabs: three), reduceMotion: true),
      );
      await tester.tap(find.text('Three'));
      await tester.pump();
      final motion = tester.widget<SmartTabItem>(tabAt(0)).scene.motion;
      expect(motion.position, 2);
      expect(motion.progressOf(2), 1);
    });
  });

  group('layout', () {
    testWidgets('auto gives equal widths when the tabs fit', (tester) async {
      setSize(tester, const Size(400, 300));
      await tester.pumpWidget(app(const SmartTabBar(tabs: three)));
      final widths = [
        for (var i = 0; i < 3; i++) tester.getSize(tabAt(i)).width,
      ];
      expect(widths.toSet(), hasLength(1));
    });

    testWidgets('auto scrolls when they do not, and shows the selected tab', (
      tester,
    ) async {
      setSize(tester, const Size(320, 300));
      final controller = TabController(
        length: 12,
        initialIndex: 11,
        vsync: tester,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(
          SmartTabBar(
            controller: controller,
            tabs: [for (var i = 0; i < 12; i++) SmartTab(label: 'Tab no. $i')],
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getRect(tabAt(11)).right, lessThanOrEqualTo(320));
      controller.animateTo(0);
      await tester.pumpAndSettle();
      expect(tester.getRect(tabAt(0)).left, greaterThanOrEqualTo(0));
      controller.animateTo(6);
      await tester.pumpAndSettle();
      expect(tester.getRect(tabAt(6)).center.dx, closeTo(160, 1));
    });

    testWidgets('scrolls to the selected tab right to left, too', (
      tester,
    ) async {
      setSize(tester, const Size(320, 300));
      for (final style in [
        SmartTabStyle.scrollableChips,
        SmartTabStyle.floatingPill,
      ]) {
        final controller = TabController(length: 12, vsync: tester);
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          app(
            SmartTabBar(
              key: ValueKey(style),
              controller: controller,
              style: style,
              tabs: [
                for (var i = 0; i < 12; i++) SmartTab(label: 'Tab no. $i'),
              ],
            ),
            direction: TextDirection.rtl,
          ),
        );
        expect(
          tester.getRect(tabAt(0)).left,
          greaterThan(tester.getRect(tabAt(1)).left),
        );
        controller.animateTo(6);
        await tester.pumpAndSettle();
        expect(tester.getRect(tabAt(6)).center.dx, closeTo(160, 5));
      }
    });

    testWidgets('fixed shortens the labels instead of scrolling', (
      tester,
    ) async {
      setSize(tester, const Size(300, 300));
      await tester.pumpWidget(
        app(
          SmartTabBar(
            layout: SmartTabLayout.fixed,
            tabs: [
              for (var i = 0; i < 4; i++)
                const SmartTab(label: 'A long label', icon: Icons.home),
            ],
          ),
        ),
      );
      expect(tester.getRect(tabAt(3)).right, lessThanOrEqualTo(300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('no style overflows on small screens or with large text', (
      tester,
    ) async {
      for (final style in SmartTabStyle.values) {
        for (final (width, scale, height) in [
          (240.0, 1.0, null),
          (320.0, 3.0, null),
          (320.0, 3.0, 56.0),
          (320.0, 1.0, 40.0),
          (1400.0, 1.0, null),
        ]) {
          for (final layout in SmartTabLayout.values) {
            setSize(tester, Size(width, 600));
            await tester.pumpWidget(
              app(
                Center(
                  child: SmartTabBar(
                    style: style,
                    layout: layout,
                    height: height,
                    tabs: tabsFor(style),
                  ),
                ),
                textScale: scale,
              ),
            );
            expect(
              tester.takeException(),
              isNull,
              reason: '$style $width $scale $height $layout',
            );
          }
        }
      }
    });

    testWidgets('gets higher for large text, unless a height is set', (
      tester,
    ) async {
      double height() => tester.getSize(find.byType(SmartTabBar)).height;
      await tester.pumpWidget(
        app(const Center(child: SmartTabBar(tabs: three)), textScale: 4),
      );
      expect(height(), greaterThan(56));
      await tester.pumpWidget(
        app(
          const Center(child: SmartTabBar(tabs: three, height: 56)),
          textScale: 4,
        ),
      );
      expect(height(), 56);
    });

    testWidgets('has an intrinsic height', (tester) async {
      await tester.pumpWidget(
        app(
          const Column(
            children: [
              IntrinsicHeight(
                child: Row(
                  children: [
                    Expanded(child: SmartTabBar(tabs: three)),
                    VerticalDivider(),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      expect(tester.getSize(find.byType(VerticalDivider)).height, 56);
    });

    testWidgets('works in an app bar, a row and a small box', (tester) async {
      await tester.pumpWidget(
        app(
          DefaultTabController(
            length: 3,
            child: Scaffold(
              appBar: AppBar(bottom: const SmartTabBar(tabs: three)),
              body: const Column(
                children: [
                  Row(
                    children: [
                      SmartTabBar(tabs: three, layout: SmartTabLayout.auto),
                    ],
                  ),
                  SizedBox(
                    height: 34,
                    child: SmartTabBar(
                      style: SmartTabStyle.outlined,
                      tabs: three,
                    ),
                  ),
                ],
              ),
            ),
          ),
          textScale: 3,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        const SmartTabBar(
          tabs: three,
          style: SmartTabStyle.card,
        ).preferredSize.height,
        108,
      );
    });
  });

  group('content', () {
    testWidgets('badges', (tester) async {
      await tester.pumpWidget(
        app(
          const SmartTabBar(
            tabs: [
              SmartTab(label: 'A', badgeCount: 120),
              SmartTab(label: 'B', badgeCount: 0),
              SmartTab(icon: Icons.home, badgeLabel: 'New'),
            ],
          ),
        ),
      );
      expect(find.text('99+'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(find.text('New'), findsOneWidget);
    });

    testWidgets('a picture that fails shows the initials', (tester) async {
      await tester.pumpWidget(
        app(
          const SmartTabBar(
            style: SmartTabStyle.avatar,
            // The test HTTP client always answers with an error.
            tabs: [
              SmartTab(
                label: 'Dara Kim',
                image: NetworkImage('https://example.com/a.png'),
              ),
              SmartTab(label: 'Team', icon: Icons.groups),
            ],
          ),
        ),
      );
      expect(find.text('DK'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('DK'), findsOneWidget);
      expect(find.byIcon(Icons.groups), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('steps show their state', (tester) async {
      Widget bar({bool showProgress = true}) => app(
        SmartTabBar(
          style: SmartTabStyle.connected,
          showProgress: showProgress,
          tabs: const [
            SmartTab(label: 'A'),
            SmartTab(label: 'B'),
            SmartTab(label: 'C', progress: SmartTabProgress.error),
            SmartTab(label: 'D'),
          ],
        ),
      );
      await tester.pumpWidget(bar());
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(find.byIcon(Icons.check_rounded), findsNothing);
      await tester.tap(find.text('D'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNWidgets(2));
      expect(find.text('4'), findsOneWidget);
      await tester.pumpWidget(bar(showProgress: false));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.check_rounded), findsNothing);
    });

    testWidgets('selected icon, own widgets and builders', (tester) async {
      final travels = <double>[];
      await tester.pumpWidget(
        app(
          SmartTabBar(
            tabs: const [
              SmartTab(icon: Icons.home_outlined, selectedIcon: Icons.home),
              SmartTab(icon: Icons.star_outline, selectedIcon: Icons.star),
              SmartTab(child: FlutterLogo(), semanticLabel: 'Flutter'),
              SmartTab(
                label: 'L',
                leading: CircularProgressIndicator(value: 1),
              ),
            ],
            tabBuilder: (context, details, child) => KeyedSubtree(
              key: ValueKey('tab ${details.index} ${details.isSelected}'),
              child: child,
            ),
            indicatorBuilder: (context, details) {
              travels.add(details.travel);
              return const ColoredBox(key: Key('mark'), color: Colors.red);
            },
          ),
        ),
      );
      expect(find.byIcon(Icons.home), findsOneWidget);
      expect(find.byKey(const ValueKey('tab 0 true')), findsOneWidget);
      expect(find.byType(FlutterLogo), findsOneWidget);
      final mark = find.byKey(const Key('mark'));
      expect(tester.getRect(mark), tester.getRect(tabAt(0)));
      await tester.tap(find.byIcon(Icons.star_outline));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        tester.getRect(mark).left,
        greaterThan(tester.getRect(tabAt(0)).left),
      );
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(tester.getRect(mark), tester.getRect(tabAt(1)));
      expect(travels.any((t) => t > 0 && t < 1), isTrue);
    });
  });

  testWidgets('only the tabs that change are built again', (tester) async {
    final builds = List.filled(5, 0);
    await tester.pumpWidget(
      app(
        SmartTabBar(
          animation: SmartTabAnimation.slide,
          tabs: [for (var i = 0; i < 5; i++) SmartTab(label: 'T$i')],
          tabBuilder: (context, details, child) {
            builds[details.index]++;
            return child;
          },
        ),
      ),
    );
    builds.fillRange(0, 5, 0);
    await tester.tap(find.text('T1'));
    await tester.pumpAndSettle();
    expect(builds[1], greaterThan(3));
    // Once for the new selection.
    expect(builds[3], lessThanOrEqualTo(1));
    expect(builds[4], lessThanOrEqualTo(1));
  });

  testWidgets('the page is not painted again while the bar moves', (
    tester,
  ) async {
    var paints = 0;
    await tester.pumpWidget(
      app(
        Column(
          children: [
            const SmartTabBar(tabs: three),
            CustomPaint(
              size: const Size(10, 10),
              painter: _Counter(() => paints++),
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Three'));
    await tester.pump();
    paints = 0;
    await tester.pumpAndSettle();
    expect(paints, 0);
  });

  testWidgets('haptic feedback is optional', (tester) async {
    final calls = recordHaptics(tester);
    await tester.pumpWidget(app(const SmartTabBar(tabs: three)));
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(calls, isEmpty);
    await tester.pumpWidget(
      app(const SmartTabBar(tabs: three, enableHapticFeedback: true)),
    );
    await tester.tap(find.text('One'));
    await tester.pumpAndSettle();
    expect(calls, ['HapticFeedbackType.selectionClick']);
  });
}

class _Counter extends CustomPainter {
  const _Counter(this.onPaint);

  final VoidCallback onPaint;

  @override
  void paint(Canvas canvas, Size size) => onPaint();

  @override
  bool shouldRepaint(_Counter oldDelegate) => false;
}
