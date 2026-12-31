@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import '../helpers.dart';

/// Something colourful, so that glass has something to blur.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF7DD3FC), Color(0xFFC4B5FD), Color(0xFFFDA4AF)],
      ),
    ),
    child: child,
  );
}

void main() {
  // Must be reset before the end of the test body, or the test fails.
  Future<void> golden(WidgetTester tester, String name) async {
    debugDisableShadows = false;
    void repaint(RenderObject object) {
      object
        ..markNeedsPaint()
        ..visitChildren(repaint);
    }

    repaint(tester.renderObject(find.byType(MaterialApp)));
    await tester.pump(Duration.zero);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
    debugDisableShadows = true;
  }

  Widget wrap(SmartTabStyle style, Widget bar) {
    final padded = Center(
      child: Padding(padding: const EdgeInsets.all(12), child: bar),
    );
    return style == SmartTabStyle.liquidGlass
        ? Backdrop(child: padded)
        : padded;
  }

  for (final style in SmartTabStyle.values) {
    for (final brightness in Brightness.values) {
      testWidgets('${style.name} ${brightness.name}', (tester) async {
        setSize(tester, const Size(400, 140));
        await tester.pumpWidget(
          app(
            wrap(style, SmartTabBar(style: style, tabs: tabsFor(style))),
            brightness: brightness,
          ),
        );
        await tester.tap(find.text(tabsFor(style)[1].label!));
        await tester.pumpAndSettle();
        await golden(tester, '${style.name}_${brightness.name}');
      });
    }
  }

  for (final animation in SmartTabAnimation.values) {
    testWidgets('on the way: ${animation.name}', (tester) async {
      setSize(tester, const Size(400, 90));
      await tester.pumpWidget(
        app(
          wrap(
            SmartTabStyle.floatingPill,
            SmartTabBar(
              style: SmartTabStyle.floatingPill,
              animation: animation,
              tabs: tabsFor(SmartTabStyle.outlined),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Activity'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 110));
      await golden(tester, 'motion_${animation.name}');
      await tester.pumpAndSettle();
    });
  }

  testWidgets('right to left, Khmer and disabled', (tester) async {
    setSize(tester, const Size(400, 90));
    await tester.pumpWidget(
      app(
        wrap(
          SmartTabStyle.floatingPill,
          const SmartTabBar(
            style: SmartTabStyle.floatingPill,
            tabs: [
              SmartTab(label: 'ទិដ្ឋភាព', icon: Icons.dashboard_outlined),
              SmartTab(label: 'សកម្មភាព', badgeCount: 5),
              SmartTab(label: 'ព័ត៌មាន', enabled: false),
            ],
          ),
        ),
        direction: TextDirection.rtl,
        fontFamily: 'NotoSansKhmer',
      ),
    );
    await tester.pumpAndSettle();
    await golden(tester, 'khmer_rtl');
  });

  testWidgets('high contrast', (tester) async {
    setSize(tester, const Size(400, 90));
    await tester.pumpWidget(
      app(
        wrap(
          SmartTabStyle.liquidGlass,
          SmartTabBar(tabs: tabsFor(SmartTabStyle.liquidGlass)),
        ),
        highContrast: true,
      ),
    );
    await tester.pumpAndSettle();
    await golden(tester, 'high_contrast');
  });

  testWidgets('large text', (tester) async {
    setSize(tester, const Size(400, 200));
    await tester.pumpWidget(
      app(
        wrap(
          SmartTabStyle.iconBadge,
          SmartTabBar(
            style: SmartTabStyle.iconBadge,
            tabs: tabsFor(SmartTabStyle.iconBadge),
          ),
        ),
        textScale: 2,
      ),
    );
    await tester.pumpAndSettle();
    await golden(tester, 'large_text');
  });
}
