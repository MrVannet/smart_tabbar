import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';
import 'package:smart_tabbar/src/widgets/smart_tab_item.dart';

const seed = Color(0xFF4F46E5);

/// Tabs that fit [style].
List<SmartTab> tabsFor(SmartTabStyle style) => switch (style) {
  SmartTabStyle.minimalUnderline || SmartTabStyle.outlined => const [
    SmartTab(label: 'Overview'),
    SmartTab(label: 'Activity'),
    SmartTab(label: 'Details'),
  ],
  SmartTabStyle.scrollableChips => const [
    SmartTab(label: 'All'),
    SmartTab(label: 'Design', icon: Icons.brush_outlined),
    SmartTab(label: 'Development', icon: Icons.code),
    SmartTab(label: 'Marketing', badgeCount: 3),
    SmartTab(label: 'Research'),
  ],
  SmartTabStyle.iconBadge => const [
    SmartTab(label: 'Home', icon: Icons.home_outlined),
    SmartTab(label: 'Chat', icon: Icons.chat_bubble_outline, badgeCount: 12),
    SmartTab(
      label: 'Alerts',
      icon: Icons.notifications_outlined,
      showDot: true,
    ),
    SmartTab(label: 'Profile', icon: Icons.person_outline),
  ],
  SmartTabStyle.avatar => const [
    SmartTab(label: 'Sophea', badgeCount: 2),
    SmartTab(label: 'Dara Kim'),
    SmartTab(label: 'Team', icon: Icons.groups_outlined),
    SmartTab(label: 'Maly'),
    SmartTab(label: 'Rith', showDot: true),
  ],
  SmartTabStyle.card => const [
    SmartTab(label: 'Basic', subtitle: r'$9 / mo', icon: Icons.bolt_outlined),
    SmartTab(label: 'Pro', subtitle: r'$19 / mo', icon: Icons.star_outline),
    SmartTab(label: 'Team', subtitle: r'$49 / mo', icon: Icons.groups_outlined),
  ],
  SmartTabStyle.connected => const [
    SmartTab(label: 'Cart', icon: Icons.shopping_cart_outlined),
    SmartTab(label: 'Address', icon: Icons.place_outlined),
    SmartTab(label: 'Payment', icon: Icons.credit_card),
    SmartTab(label: 'Done', icon: Icons.flag_outlined),
  ],
  _ => const [
    SmartTab(label: 'Overview', icon: Icons.dashboard_outlined),
    SmartTab(label: 'Activity', badgeCount: 5),
    SmartTab(label: 'Details'),
  ],
};

/// A Material app with [child] at the top.
Widget app(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  bool reduceMotion = false,
  bool highContrast = false,
  String? fontFamily,
  SmartTabThemeData? extension,
}) => MaterialApp(
  debugShowCheckedModeBanner: false,
  theme: ThemeData(
    colorSchemeSeed: seed,
    brightness: brightness,
    fontFamily: fontFamily,
    extensions: [?extension],
  ),
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        disableAnimations: reduceMotion,
        highContrast: highContrast,
      ),
      child: Directionality(
        textDirection: direction,
        child: Scaffold(body: child),
      ),
    ),
  ),
);

void setSize(WidgetTester tester, Size size) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = size;
  addTearDown(tester.view.reset);
}

/// The item at [index].
Finder tabAt(int index) => find.byType(SmartTabItem).at(index);

/// Records the haptic feedback of the test.
List<Object?> recordHaptics(WidgetTester tester) {
  final calls = <Object?>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      if (call.method == 'HapticFeedback.vibrate') calls.add(call.arguments);
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  return calls;
}
