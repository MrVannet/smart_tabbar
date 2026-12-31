import '../enums/smart_tab_enums.dart';
import 'avatar_tabbar.dart';
import 'card_tabbar.dart';
import 'connected_tabbar.dart';
import 'floating_pill_tabbar.dart';
import 'gradient_tabbar.dart';
import 'icon_badge_tabbar.dart';
import 'liquid_glass_tabbar.dart';
import 'material_expressive_tabbar.dart';
import 'minimal_underline_tabbar.dart';
import 'outlined_tabbar.dart';
import 'scrollable_chips_tabbar.dart';
import 'segmented_button_tabbar.dart';
import 'smart_tab_style_delegate.dart';
import 'soft_ui_tabbar.dart';

/// What draws [style].
SmartTabStyleDelegate delegateOf(SmartTabStyle style) => switch (style) {
  SmartTabStyle.liquidGlass => const LiquidGlassTabStyle(),
  SmartTabStyle.floatingPill => const FloatingPillTabStyle(),
  SmartTabStyle.materialExpressive => const MaterialExpressiveTabStyle(),
  SmartTabStyle.minimalUnderline => const MinimalUnderlineTabStyle(),
  SmartTabStyle.gradient => const GradientTabStyle(),
  SmartTabStyle.outlined => const OutlinedTabStyle(),
  SmartTabStyle.softUI => const SoftUITabStyle(),
  SmartTabStyle.scrollableChips => const ScrollableChipsTabStyle(),
  SmartTabStyle.iconBadge => const IconBadgeTabStyle(),
  SmartTabStyle.segmentedButton => const SegmentedButtonTabStyle(),
  SmartTabStyle.avatar => const AvatarTabStyle(),
  SmartTabStyle.card => const CardTabStyle(),
  SmartTabStyle.connected => const ConnectedTabStyle(),
};
