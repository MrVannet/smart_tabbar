import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

/// The name and the purpose of each style.
(String, String) describe(SmartTabStyle style) => switch (style) {
  SmartTabStyle.liquidGlass => (
    'Liquid Glass',
    'Blurred glass with a fluid indicator',
  ),
  SmartTabStyle.floatingPill => (
    'Floating Pill',
    'A raised container with a sliding capsule',
  ),
  SmartTabStyle.materialExpressive => (
    'Material 3 Expressive',
    'Tonal shapes that morph',
  ),
  SmartTabStyle.minimalUnderline => (
    'Minimal Underline',
    'Plain text with an animated line',
  ),
  SmartTabStyle.gradient => ('Gradient', 'Colours that change on the way'),
  SmartTabStyle.outlined => ('Outlined', 'An outline that moves'),
  SmartTabStyle.softUI => ('Soft UI', 'Neumorphic light and shadow'),
  SmartTabStyle.scrollableChips => (
    'Scrollable Chips',
    'Filters that scroll to the selected one',
  ),
  SmartTabStyle.iconBadge => ('Icon & Badge', 'Counters and status dots'),
  SmartTabStyle.segmentedButton => (
    'Segmented Button',
    'Joined buttons with separators',
  ),
  SmartTabStyle.avatar => ('Avatar', 'Pictures with an animated ring'),
  SmartTabStyle.card => ('Card', 'A card with details for each tab'),
  SmartTabStyle.connected => ('Connected', 'Steps joined by a line'),
};

/// Tabs that suit [style].
List<SmartTab> samplesFor(SmartTabStyle style) => switch (style) {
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
    SmartTab(label: 'Research', icon: Icons.science_outlined),
    SmartTab(label: 'Support'),
    SmartTab(label: 'Finance'),
  ],
  SmartTabStyle.iconBadge => const [
    SmartTab(
      label: 'Home',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home_rounded,
    ),
    SmartTab(
      label: 'Chat',
      icon: Icons.chat_bubble_outline_rounded,
      selectedIcon: Icons.chat_bubble_rounded,
      badgeCount: 12,
    ),
    SmartTab(
      label: 'Alerts',
      icon: Icons.notifications_outlined,
      selectedIcon: Icons.notifications_rounded,
      showDot: true,
    ),
    SmartTab(
      label: 'Profile',
      icon: Icons.person_outline_rounded,
      selectedIcon: Icons.person_rounded,
    ),
  ],
  SmartTabStyle.segmentedButton => const [
    SmartTab(label: 'Day'),
    SmartTab(label: 'Week'),
    SmartTab(label: 'Month'),
    SmartTab(label: 'Year'),
  ],
  SmartTabStyle.avatar => const [
    SmartTab(label: 'Sophea', badgeCount: 2),
    SmartTab(label: 'Dara Kim'),
    SmartTab(label: 'Team', icon: Icons.groups_rounded),
    SmartTab(label: 'Maly', showDot: true, badgeColor: Color(0xFF16A34A)),
    SmartTab(label: 'Rith Sok'),
    SmartTab(label: 'Bopha'),
  ],
  SmartTabStyle.card => const [
    SmartTab(label: 'Basic', subtitle: r'$9 / mo', icon: Icons.bolt_rounded),
    SmartTab(label: 'Pro', subtitle: r'$19 / mo', icon: Icons.star_rounded),
    SmartTab(label: 'Team', subtitle: r'$49 / mo', icon: Icons.groups_rounded),
  ],
  SmartTabStyle.connected => const [
    SmartTab(label: 'Cart', icon: Icons.shopping_cart_outlined),
    SmartTab(label: 'Address', icon: Icons.place_outlined),
    SmartTab(label: 'Payment', icon: Icons.credit_card_rounded),
    SmartTab(label: 'Done', icon: Icons.flag_outlined),
  ],
  _ => const [
    SmartTab(label: 'Home', icon: Icons.home_outlined),
    SmartTab(label: 'Activity', icon: Icons.analytics_outlined, badgeCount: 5),
    SmartTab(label: 'Info', icon: Icons.info_outline_rounded),
  ],
};
