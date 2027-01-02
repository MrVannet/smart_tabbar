import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import '../widgets/common.dart';
import 'gallery_screen.dart';
import 'liquid_glass_screen.dart';

/// Answers to "how do I ...".
class RecipesScreen extends StatelessWidget {
  const RecipesScreen({super.key});

  @override
  Widget build(BuildContext context) => const PageBody(
    child: CardGrid(
      children: [
        _GlassScreen(),
        _DynamicTabs(),
        _DisabledTabs(),
        _Checkout(),
        _KhmerTabs(),
        _CustomTabs(),
        _CupertinoTabs(),
      ],
    ),
  );
}

class _GlassScreen extends StatelessWidget {
  const _GlassScreen();

  @override
  Widget build(BuildContext context) => Section(
    title: 'A screen with Liquid Glass',
    subtitle: 'Home, Order and Setting scroll behind the bar',
    child: FilledButton.tonal(
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const LiquidGlassScreen()),
      ),
      child: const Text('Open the screen'),
    ),
  );
}

class _DynamicTabs extends StatefulWidget {
  const _DynamicTabs();

  @override
  State<_DynamicTabs> createState() => _DynamicTabsState();
}

class _DynamicTabsState extends State<_DynamicTabs> {
  int _count = 3;

  @override
  Widget build(BuildContext context) => Section(
    title: 'Add and remove tabs',
    subtitle: 'The controller changes together with the tabs',
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Remove a tab',
          onPressed: _count > 1 ? () => setState(() => _count--) : null,
          icon: const Icon(Icons.remove_rounded),
        ),
        IconButton(
          tooltip: 'Add a tab',
          onPressed: () => setState(() => _count++),
          icon: const Icon(Icons.add_rounded),
        ),
      ],
    ),
    child: OwnTabs(
      length: _count,
      builder: (controller) => SmartTabBar(
        controller: controller,
        style: SmartTabStyle.floatingPill,
        tabs: [
          for (var i = 0; i < _count; i++) SmartTab(label: 'File ${i + 1}'),
        ],
      ),
    ),
  );
}

class _DisabledTabs extends StatelessWidget {
  const _DisabledTabs();

  @override
  Widget build(BuildContext context) => Section(
    title: 'Disabled tabs',
    subtitle: 'Swipes and arrow keys go past them',
    child: OwnTabs(
      length: 3,
      builder: (controller) => Column(
        children: [
          SmartTabBar(
            controller: controller,
            style: SmartTabStyle.gradient,
            tabs: const [
              SmartTab(label: 'Free'),
              SmartTab(
                label: 'Locked',
                icon: Icons.lock_outline_rounded,
                enabled: false,
              ),
              SmartTab(label: 'Trial', badgeLabel: 'New'),
            ],
          ),
          SizedBox(
            height: 90,
            child: TabBarView(
              controller: controller,
              children: const [
                Center(child: Text('Free. Swipe to the side.')),
                Center(child: Text('Nobody gets here')),
                Center(child: Text('Trial')),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Checkout extends StatelessWidget {
  const _Checkout();

  @override
  Widget build(BuildContext context) => Section(
    title: 'Steps with a state',
    subtitle: 'A step can be completed, pending or failed',
    child: OwnTabs(
      length: 4,
      builder: (controller) => SmartTabBar(
        controller: controller,
        style: SmartTabStyle.connected,
        tabs: const [
          SmartTab(label: 'Order'),
          SmartTab(label: 'Payment', progress: SmartTabProgress.error),
          SmartTab(label: 'Delivery'),
          SmartTab(label: 'Review'),
        ],
      ),
    ),
  );
}

class _KhmerTabs extends StatelessWidget {
  const _KhmerTabs();

  @override
  Widget build(BuildContext context) => Section(
    title: 'Khmer, and right to left',
    subtitle: 'The bar makes room for tall scripts',
    child: SmartTabTheme(
      data: const SmartTabThemeData(
        labelStyle: TextStyle(fontFamily: 'NotoSansKhmer'),
      ),
      child: Column(
        spacing: 12,
        children: [
          for (final direction in TextDirection.values.reversed)
            Directionality(
              textDirection: direction,
              child: OwnTabs(
                length: 3,
                builder: (controller) => SmartTabBar(
                  controller: controller,
                  style: SmartTabStyle.materialExpressive,
                  tabs: const [
                    SmartTab(label: 'ទិដ្ឋភាព'),
                    SmartTab(label: 'សកម្មភាព', badgeCount: 5),
                    SmartTab(label: 'ព័ត៌មាន'),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _CustomTabs extends StatelessWidget {
  const _CustomTabs();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Section(
      title: 'Own content and indicator',
      subtitle: 'With tabBuilder and indicatorBuilder',
      child: OwnTabs(
        length: 3,
        builder: (controller) => SmartTabBar(
          controller: controller,
          style: SmartTabStyle.floatingPill,
          theme: SmartTabThemeData(selectedColor: scheme.onTertiaryContainer),
          tabs: const [
            SmartTab(label: 'Sun', icon: Icons.wb_sunny_outlined),
            SmartTab(label: 'Rain', icon: Icons.water_drop_outlined),
            SmartTab(label: 'Snow', icon: Icons.ac_unit_rounded),
          ],
          tabBuilder: (context, details, child) =>
              Transform.rotate(angle: details.progress * -0.05, child: child),
          indicatorBuilder: (context, details) => DecoratedBox(
            decoration: ShapeDecoration(
              color: scheme.tertiaryContainer,
              shape: StarBorder.polygon(
                sides: 6,
                pointRounding: 0.5,
                side: BorderSide(color: scheme.tertiary, width: 1.5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CupertinoTabs extends StatelessWidget {
  const _CupertinoTabs();

  @override
  Widget build(BuildContext context) => Section(
    title: 'In a Cupertino app',
    subtitle: 'The colour comes from CupertinoThemeData',
    child: SizedBox(
      height: 96,
      child: cupertino.CupertinoApp(
        debugShowCheckedModeBanner: false,
        theme: cupertino.CupertinoThemeData(
          brightness: Theme.of(context).brightness,
          primaryColor: const Color(0xFF0A60D0),
        ),
        home: const cupertino.CupertinoPageScaffold(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: SmartTabBar(
                style: SmartTabStyle.segmentedButton,
                theme: SmartTabThemeData(indicatorColor: Color(0xFF0A60D0)),
                tabs: [
                  SmartTab(label: 'Map'),
                  SmartTab(label: 'Transit'),
                  SmartTab(label: 'Satellite'),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
