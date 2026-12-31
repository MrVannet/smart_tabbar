import 'package:material_ui/material_ui.dart';

import '../enums/smart_tab_enums.dart';
import '../models/smart_glass_config.dart';
import 'smart_tab_theme_data.dart';

/// The values of a [SmartTabThemeData] after the style filled the gaps.
@immutable
class SmartTabTokens {
  /// Reads [data], which must have every value that a style needs.
  const SmartTabTokens(this.data);

  /// The values.
  final SmartTabThemeData data;

  /// The surface of the bar. For styles without one, the surface of each tab.
  Color get backgroundColor => data.backgroundColor!;

  /// The label of the selected tab.
  Color get selectedColor => data.selectedColor!;

  /// The labels of the other tabs.
  Color get unselectedColor => data.unselectedColor!;

  /// The labels and icons of disabled tabs.
  Color get disabledColor => data.disabledColor!;

  /// The indicator.
  Color get indicatorColor => data.indicatorColor!;

  /// Outlines and dividers.
  Color get borderColor => data.borderColor!;

  /// The shadows that come from [elevation].
  Color get shadowColor => data.shadowColor!;

  /// The ring around the tab with the keyboard focus.
  Color get focusColor => data.focusColor!;

  /// The lines between the segments.
  Color get separatorColor => data.separatorColor!;

  /// The line between connected nodes that is not reached yet.
  Color get lineColor => data.lineColor!;

  /// The badge.
  Color get badgeColor => data.badgeColor!;

  /// The text on the badge.
  Color get badgeTextColor => data.badgeTextColor!;

  /// The colours of gradients. At least two.
  List<Color> get gradientColors => data.gradientColors!;

  /// The text style of the selected label. Its colour is not used.
  TextStyle get labelStyle => data.labelStyle!;

  /// The size of the icons.
  double get iconSize => data.iconSize!;

  /// The height of the bar. Text stops growing at what fits.
  double get height => data.height!;

  /// The smallest width of a tab.
  double get minTabWidth => data.minTabWidth!;

  /// The largest width of a tab.
  double get maxTabWidth => data.maxTabWidth!;

  /// The space between the edge of the bar and the tabs.
  EdgeInsetsGeometry get padding => data.padding!;

  /// The space around the content of a tab.
  EdgeInsetsGeometry get tabPadding => data.tabPadding!;

  /// The space between the tabs.
  double get spacing => data.spacing!;

  /// The space between the icon and the label.
  double get iconSpacing => data.iconSpacing!;

  /// Where the icon is.
  SmartTabIconPosition get iconPosition => data.iconPosition!;

  /// The corners of the bar. For styles without a surface, of each tab.
  double get borderRadius => data.borderRadius!;

  /// The width of outlines.
  double get borderWidth => data.borderWidth!;

  /// The strength of the shadow.
  double get elevation => data.elevation!;

  /// The shape of the indicator.
  SmartIndicatorShape get indicatorShape => data.indicatorShape!;

  /// The edge that a line or a dot sits on.
  SmartIndicatorPosition get indicatorPosition => data.indicatorPosition!;

  /// The height of a line, or the size of a dot.
  double get indicatorThickness => data.indicatorThickness!;

  /// The space between the edge of the tab and the indicator.
  EdgeInsetsGeometry get indicatorPadding => data.indicatorPadding!;

  /// The look of the glass.
  SmartGlassConfig get glass => data.glass!;

  /// The height of a badge with text. A dot is half as large.
  double get badgeSize => data.badgeSize!;

  /// The size of pictures in the avatar style.
  double get avatarSize => data.avatarSize!;

  /// The shape of pictures.
  SmartAvatarShape get avatarShape => data.avatarShape!;

  /// The width of the ring around a selected picture.
  double get ringWidth => data.ringWidth!;

  /// The width of the lines between the segments.
  double get separatorWidth => data.separatorWidth!;

  /// The thickness of the line between connected nodes.
  double get lineThickness => data.lineThickness!;

  /// The size of connected nodes.
  double get nodeSize => data.nodeSize!;

  /// The text style of the other labels.
  TextStyle get unselectedLabelStyle => data.unselectedLabelStyle ?? labelStyle;

  /// The label colour at [progress] from not selected to selected.
  Color labelColor(double progress) =>
      Color.lerp(unselectedColor, selectedColor, progress)!;

  /// The icon colour at [progress] from not selected to selected.
  Color iconColor(double progress) => Color.lerp(
    data.unselectedIconColor ?? unselectedColor,
    data.selectedIconColor ?? selectedColor,
    progress,
  )!;
}
