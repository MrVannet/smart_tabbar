import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../enums/smart_tab_enums.dart';
import '../models/smart_glass_config.dart';

/// Colours, sizes and shapes of a tab bar.
///
/// Every value is optional. What is left out comes from the style and the
/// [ColorScheme] of the app. Set it for one bar with `SmartTabBar.theme`, for a
/// part of the app with `SmartTabTheme`, or for the whole app in
/// [ThemeData.extensions].
@immutable
class SmartTabThemeData extends ThemeExtension<SmartTabThemeData>
    with Diagnosticable {
  /// Creates a theme.
  const SmartTabThemeData({
    this.backgroundColor,
    this.selectedColor,
    this.unselectedColor,
    this.disabledColor,
    this.selectedIconColor,
    this.unselectedIconColor,
    this.indicatorColor,
    this.borderColor,
    this.shadowColor,
    this.focusColor,
    this.separatorColor,
    this.lineColor,
    this.badgeColor,
    this.badgeTextColor,
    this.gradientColors,
    this.labelStyle,
    this.unselectedLabelStyle,
    this.iconSize,
    this.height,
    this.tabWidth,
    this.minTabWidth,
    this.maxTabWidth,
    this.padding,
    this.tabPadding,
    this.spacing,
    this.iconSpacing,
    this.iconPosition,
    this.borderRadius,
    this.borderWidth,
    this.elevation,
    this.shadows,
    this.indicatorShape,
    this.indicatorPosition,
    this.indicatorRadius,
    this.indicatorThickness,
    this.indicatorWidth,
    this.indicatorPadding,
    this.glass,
    this.badgeSize,
    this.avatarSize,
    this.avatarShape,
    this.ringWidth,
    this.separatorWidth,
    this.lineThickness,
    this.nodeSize,
  });

  /// The surface of the bar. For styles without one, the surface of each tab.
  final Color? backgroundColor;

  /// The label of the selected tab.
  final Color? selectedColor;

  /// The labels of the other tabs.
  final Color? unselectedColor;

  /// The labels and icons of disabled tabs.
  final Color? disabledColor;

  /// The icon of the selected tab. Defaults to [selectedColor].
  final Color? selectedIconColor;

  /// The icons of the other tabs. Defaults to [unselectedColor].
  final Color? unselectedIconColor;

  /// The indicator.
  final Color? indicatorColor;

  /// Outlines and dividers.
  final Color? borderColor;

  /// The shadows that come from [elevation].
  final Color? shadowColor;

  /// The ring around the tab with the keyboard focus.
  final Color? focusColor;

  /// The lines between the segments.
  final Color? separatorColor;

  /// The line between connected nodes that is not reached yet.
  final Color? lineColor;

  /// The badge.
  final Color? badgeColor;

  /// The text on the badge.
  final Color? badgeTextColor;

  /// The colours of gradients. At least two.
  final List<Color>? gradientColors;

  /// The text style of the selected label. Its colour is not used.
  final TextStyle? labelStyle;

  /// The text style of the other labels. Defaults to [labelStyle].
  final TextStyle? unselectedLabelStyle;

  /// The size of the icons.
  final double? iconSize;

  /// The height of the bar. Text stops growing at what fits.
  final double? height;

  /// The width of every tab. Without it, the layout decides.
  final double? tabWidth;

  /// The smallest width of a tab.
  final double? minTabWidth;

  /// The largest width of a tab.
  final double? maxTabWidth;

  /// The space between the edge of the bar and the tabs.
  final EdgeInsetsGeometry? padding;

  /// The space around the content of a tab.
  final EdgeInsetsGeometry? tabPadding;

  /// The space between the tabs.
  final double? spacing;

  /// The space between the icon and the label.
  final double? iconSpacing;

  /// Where the icon is.
  final SmartTabIconPosition? iconPosition;

  /// The corners of the bar. For styles without a surface, of each tab.
  final double? borderRadius;

  /// The width of outlines.
  final double? borderWidth;

  /// The strength of the shadow.
  final double? elevation;

  /// Shadows to use instead of the ones from [elevation].
  final List<BoxShadow>? shadows;

  /// The shape of the indicator.
  final SmartIndicatorShape? indicatorShape;

  /// The edge that a line or a dot sits on.
  final SmartIndicatorPosition? indicatorPosition;

  /// The corners of the indicator. Defaults to what fits [borderRadius].
  final double? indicatorRadius;

  /// The height of a line, or the size of a dot.
  final double? indicatorThickness;

  /// The width of a line. Defaults to the width of the content.
  final double? indicatorWidth;

  /// The space between the edge of the tab and the indicator.
  final EdgeInsetsGeometry? indicatorPadding;

  /// The look of the glass.
  final SmartGlassConfig? glass;

  /// The height of a badge with text. A dot is half as large.
  final double? badgeSize;

  /// The size of pictures in the avatar style.
  final double? avatarSize;

  /// The shape of pictures.
  final SmartAvatarShape? avatarShape;

  /// The width of the ring around a selected picture.
  final double? ringWidth;

  /// The width of the lines between the segments.
  final double? separatorWidth;

  /// The thickness of the line between connected nodes.
  final double? lineThickness;

  /// The size of connected nodes.
  final double? nodeSize;

  /// A copy with other values.
  @override
  SmartTabThemeData copyWith({
    Color? backgroundColor,
    Color? selectedColor,
    Color? unselectedColor,
    Color? disabledColor,
    Color? selectedIconColor,
    Color? unselectedIconColor,
    Color? indicatorColor,
    Color? borderColor,
    Color? shadowColor,
    Color? focusColor,
    Color? separatorColor,
    Color? lineColor,
    Color? badgeColor,
    Color? badgeTextColor,
    List<Color>? gradientColors,
    TextStyle? labelStyle,
    TextStyle? unselectedLabelStyle,
    double? iconSize,
    double? height,
    double? tabWidth,
    double? minTabWidth,
    double? maxTabWidth,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? tabPadding,
    double? spacing,
    double? iconSpacing,
    SmartTabIconPosition? iconPosition,
    double? borderRadius,
    double? borderWidth,
    double? elevation,
    List<BoxShadow>? shadows,
    SmartIndicatorShape? indicatorShape,
    SmartIndicatorPosition? indicatorPosition,
    double? indicatorRadius,
    double? indicatorThickness,
    double? indicatorWidth,
    EdgeInsetsGeometry? indicatorPadding,
    SmartGlassConfig? glass,
    double? badgeSize,
    double? avatarSize,
    SmartAvatarShape? avatarShape,
    double? ringWidth,
    double? separatorWidth,
    double? lineThickness,
    double? nodeSize,
  }) => SmartTabThemeData(
    backgroundColor: backgroundColor ?? this.backgroundColor,
    selectedColor: selectedColor ?? this.selectedColor,
    unselectedColor: unselectedColor ?? this.unselectedColor,
    disabledColor: disabledColor ?? this.disabledColor,
    selectedIconColor: selectedIconColor ?? this.selectedIconColor,
    unselectedIconColor: unselectedIconColor ?? this.unselectedIconColor,
    indicatorColor: indicatorColor ?? this.indicatorColor,
    borderColor: borderColor ?? this.borderColor,
    shadowColor: shadowColor ?? this.shadowColor,
    focusColor: focusColor ?? this.focusColor,
    separatorColor: separatorColor ?? this.separatorColor,
    lineColor: lineColor ?? this.lineColor,
    badgeColor: badgeColor ?? this.badgeColor,
    badgeTextColor: badgeTextColor ?? this.badgeTextColor,
    gradientColors: gradientColors ?? this.gradientColors,
    labelStyle: labelStyle ?? this.labelStyle,
    unselectedLabelStyle: unselectedLabelStyle ?? this.unselectedLabelStyle,
    iconSize: iconSize ?? this.iconSize,
    height: height ?? this.height,
    tabWidth: tabWidth ?? this.tabWidth,
    minTabWidth: minTabWidth ?? this.minTabWidth,
    maxTabWidth: maxTabWidth ?? this.maxTabWidth,
    padding: padding ?? this.padding,
    tabPadding: tabPadding ?? this.tabPadding,
    spacing: spacing ?? this.spacing,
    iconSpacing: iconSpacing ?? this.iconSpacing,
    iconPosition: iconPosition ?? this.iconPosition,
    borderRadius: borderRadius ?? this.borderRadius,
    borderWidth: borderWidth ?? this.borderWidth,
    elevation: elevation ?? this.elevation,
    shadows: shadows ?? this.shadows,
    indicatorShape: indicatorShape ?? this.indicatorShape,
    indicatorPosition: indicatorPosition ?? this.indicatorPosition,
    indicatorRadius: indicatorRadius ?? this.indicatorRadius,
    indicatorThickness: indicatorThickness ?? this.indicatorThickness,
    indicatorWidth: indicatorWidth ?? this.indicatorWidth,
    indicatorPadding: indicatorPadding ?? this.indicatorPadding,
    glass: glass ?? this.glass,
    badgeSize: badgeSize ?? this.badgeSize,
    avatarSize: avatarSize ?? this.avatarSize,
    avatarShape: avatarShape ?? this.avatarShape,
    ringWidth: ringWidth ?? this.ringWidth,
    separatorWidth: separatorWidth ?? this.separatorWidth,
    lineThickness: lineThickness ?? this.lineThickness,
    nodeSize: nodeSize ?? this.nodeSize,
  );

  /// This theme with the values that [other] has on top.
  SmartTabThemeData merge(SmartTabThemeData? other) => other == null
      ? this
      : copyWith(
          backgroundColor: other.backgroundColor,
          selectedColor: other.selectedColor,
          unselectedColor: other.unselectedColor,
          disabledColor: other.disabledColor,
          selectedIconColor: other.selectedIconColor,
          unselectedIconColor: other.unselectedIconColor,
          indicatorColor: other.indicatorColor,
          borderColor: other.borderColor,
          shadowColor: other.shadowColor,
          focusColor: other.focusColor,
          separatorColor: other.separatorColor,
          lineColor: other.lineColor,
          badgeColor: other.badgeColor,
          badgeTextColor: other.badgeTextColor,
          gradientColors: other.gradientColors,
          labelStyle: other.labelStyle,
          unselectedLabelStyle: other.unselectedLabelStyle,
          iconSize: other.iconSize,
          height: other.height,
          tabWidth: other.tabWidth,
          minTabWidth: other.minTabWidth,
          maxTabWidth: other.maxTabWidth,
          padding: other.padding,
          tabPadding: other.tabPadding,
          spacing: other.spacing,
          iconSpacing: other.iconSpacing,
          iconPosition: other.iconPosition,
          borderRadius: other.borderRadius,
          borderWidth: other.borderWidth,
          elevation: other.elevation,
          shadows: other.shadows,
          indicatorShape: other.indicatorShape,
          indicatorPosition: other.indicatorPosition,
          indicatorRadius: other.indicatorRadius,
          indicatorThickness: other.indicatorThickness,
          indicatorWidth: other.indicatorWidth,
          indicatorPadding: other.indicatorPadding,
          glass: other.glass,
          badgeSize: other.badgeSize,
          avatarSize: other.avatarSize,
          avatarShape: other.avatarShape,
          ringWidth: other.ringWidth,
          separatorWidth: other.separatorWidth,
          lineThickness: other.lineThickness,
          nodeSize: other.nodeSize,
        );

  // A value that only one side has must not grow from nothing.
  static double? _number(double? a, double? b, double t) =>
      a == null || b == null ? (t < 0.5 ? a : b) : lerpDouble(a, b, t);

  @override
  SmartTabThemeData lerp(SmartTabThemeData? other, double t) {
    if (other == null) return this;
    return SmartTabThemeData(
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t),
      selectedColor: Color.lerp(selectedColor, other.selectedColor, t),
      unselectedColor: Color.lerp(unselectedColor, other.unselectedColor, t),
      disabledColor: Color.lerp(disabledColor, other.disabledColor, t),
      selectedIconColor: Color.lerp(
        selectedIconColor,
        other.selectedIconColor,
        t,
      ),
      unselectedIconColor: Color.lerp(
        unselectedIconColor,
        other.unselectedIconColor,
        t,
      ),
      indicatorColor: Color.lerp(indicatorColor, other.indicatorColor, t),
      borderColor: Color.lerp(borderColor, other.borderColor, t),
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t),
      focusColor: Color.lerp(focusColor, other.focusColor, t),
      separatorColor: Color.lerp(separatorColor, other.separatorColor, t),
      lineColor: Color.lerp(lineColor, other.lineColor, t),
      badgeColor: Color.lerp(badgeColor, other.badgeColor, t),
      badgeTextColor: Color.lerp(badgeTextColor, other.badgeTextColor, t),
      gradientColors: t < 0.5 ? gradientColors : other.gradientColors,
      labelStyle: TextStyle.lerp(labelStyle, other.labelStyle, t),
      unselectedLabelStyle: TextStyle.lerp(
        unselectedLabelStyle,
        other.unselectedLabelStyle,
        t,
      ),
      iconSize: _number(iconSize, other.iconSize, t),
      height: _number(height, other.height, t),
      tabWidth: _number(tabWidth, other.tabWidth, t),
      minTabWidth: _number(minTabWidth, other.minTabWidth, t),
      maxTabWidth: _number(maxTabWidth, other.maxTabWidth, t),
      padding: EdgeInsetsGeometry.lerp(padding, other.padding, t),
      tabPadding: EdgeInsetsGeometry.lerp(tabPadding, other.tabPadding, t),
      spacing: _number(spacing, other.spacing, t),
      iconSpacing: _number(iconSpacing, other.iconSpacing, t),
      iconPosition: t < 0.5 ? iconPosition : other.iconPosition,
      borderRadius: _number(borderRadius, other.borderRadius, t),
      borderWidth: _number(borderWidth, other.borderWidth, t),
      elevation: _number(elevation, other.elevation, t),
      shadows: t < 0.5 ? shadows : other.shadows,
      indicatorShape: t < 0.5 ? indicatorShape : other.indicatorShape,
      indicatorPosition: t < 0.5 ? indicatorPosition : other.indicatorPosition,
      indicatorRadius: _number(indicatorRadius, other.indicatorRadius, t),
      indicatorThickness: _number(
        indicatorThickness,
        other.indicatorThickness,
        t,
      ),
      indicatorWidth: _number(indicatorWidth, other.indicatorWidth, t),
      indicatorPadding: EdgeInsetsGeometry.lerp(
        indicatorPadding,
        other.indicatorPadding,
        t,
      ),
      glass: SmartGlassConfig.lerp(glass, other.glass, t),
      badgeSize: _number(badgeSize, other.badgeSize, t),
      avatarSize: _number(avatarSize, other.avatarSize, t),
      avatarShape: t < 0.5 ? avatarShape : other.avatarShape,
      ringWidth: _number(ringWidth, other.ringWidth, t),
      separatorWidth: _number(separatorWidth, other.separatorWidth, t),
      lineThickness: _number(lineThickness, other.lineThickness, t),
      nodeSize: _number(nodeSize, other.nodeSize, t),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SmartTabThemeData &&
      other.backgroundColor == backgroundColor &&
      other.selectedColor == selectedColor &&
      other.unselectedColor == unselectedColor &&
      other.disabledColor == disabledColor &&
      other.selectedIconColor == selectedIconColor &&
      other.unselectedIconColor == unselectedIconColor &&
      other.indicatorColor == indicatorColor &&
      other.borderColor == borderColor &&
      other.shadowColor == shadowColor &&
      other.focusColor == focusColor &&
      other.separatorColor == separatorColor &&
      other.lineColor == lineColor &&
      other.badgeColor == badgeColor &&
      other.badgeTextColor == badgeTextColor &&
      listEquals(other.gradientColors, gradientColors) &&
      other.labelStyle == labelStyle &&
      other.unselectedLabelStyle == unselectedLabelStyle &&
      other.iconSize == iconSize &&
      other.height == height &&
      other.tabWidth == tabWidth &&
      other.minTabWidth == minTabWidth &&
      other.maxTabWidth == maxTabWidth &&
      other.padding == padding &&
      other.tabPadding == tabPadding &&
      other.spacing == spacing &&
      other.iconSpacing == iconSpacing &&
      other.iconPosition == iconPosition &&
      other.borderRadius == borderRadius &&
      other.borderWidth == borderWidth &&
      other.elevation == elevation &&
      listEquals(other.shadows, shadows) &&
      other.indicatorShape == indicatorShape &&
      other.indicatorPosition == indicatorPosition &&
      other.indicatorRadius == indicatorRadius &&
      other.indicatorThickness == indicatorThickness &&
      other.indicatorWidth == indicatorWidth &&
      other.indicatorPadding == indicatorPadding &&
      other.glass == glass &&
      other.badgeSize == badgeSize &&
      other.avatarSize == avatarSize &&
      other.avatarShape == avatarShape &&
      other.ringWidth == ringWidth &&
      other.separatorWidth == separatorWidth &&
      other.lineThickness == lineThickness &&
      other.nodeSize == nodeSize;

  @override
  int get hashCode => Object.hashAll([
    backgroundColor,
    selectedColor,
    unselectedColor,
    disabledColor,
    selectedIconColor,
    unselectedIconColor,
    indicatorColor,
    borderColor,
    shadowColor,
    focusColor,
    separatorColor,
    lineColor,
    badgeColor,
    badgeTextColor,
    ...?gradientColors,
    labelStyle,
    unselectedLabelStyle,
    iconSize,
    height,
    tabWidth,
    minTabWidth,
    maxTabWidth,
    padding,
    tabPadding,
    spacing,
    iconSpacing,
    iconPosition,
    borderRadius,
    borderWidth,
    elevation,
    ...?shadows,
    indicatorShape,
    indicatorPosition,
    indicatorRadius,
    indicatorThickness,
    indicatorWidth,
    indicatorPadding,
    glass,
    badgeSize,
    avatarSize,
    avatarShape,
    ringWidth,
    separatorWidth,
    lineThickness,
    nodeSize,
  ]);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty(
          'backgroundColor',
          backgroundColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty('selectedColor', selectedColor, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty(
          'unselectedColor',
          unselectedColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty('disabledColor', disabledColor, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty(
          'selectedIconColor',
          selectedIconColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'unselectedIconColor',
          unselectedIconColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'indicatorColor',
          indicatorColor,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty('borderColor', borderColor, defaultValue: null))
      ..add(DiagnosticsProperty('shadowColor', shadowColor, defaultValue: null))
      ..add(DiagnosticsProperty('focusColor', focusColor, defaultValue: null))
      ..add(
        DiagnosticsProperty(
          'separatorColor',
          separatorColor,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty('lineColor', lineColor, defaultValue: null))
      ..add(DiagnosticsProperty('badgeColor', badgeColor, defaultValue: null))
      ..add(
        DiagnosticsProperty(
          'badgeTextColor',
          badgeTextColor,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'gradientColors',
          gradientColors,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty('labelStyle', labelStyle, defaultValue: null))
      ..add(
        DiagnosticsProperty(
          'unselectedLabelStyle',
          unselectedLabelStyle,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty('iconSize', iconSize, defaultValue: null))
      ..add(DiagnosticsProperty('height', height, defaultValue: null))
      ..add(DiagnosticsProperty('tabWidth', tabWidth, defaultValue: null))
      ..add(DiagnosticsProperty('minTabWidth', minTabWidth, defaultValue: null))
      ..add(DiagnosticsProperty('maxTabWidth', maxTabWidth, defaultValue: null))
      ..add(DiagnosticsProperty('padding', padding, defaultValue: null))
      ..add(DiagnosticsProperty('tabPadding', tabPadding, defaultValue: null))
      ..add(DiagnosticsProperty('spacing', spacing, defaultValue: null))
      ..add(DiagnosticsProperty('iconSpacing', iconSpacing, defaultValue: null))
      ..add(
        DiagnosticsProperty('iconPosition', iconPosition, defaultValue: null),
      )
      ..add(
        DiagnosticsProperty('borderRadius', borderRadius, defaultValue: null),
      )
      ..add(DiagnosticsProperty('borderWidth', borderWidth, defaultValue: null))
      ..add(DiagnosticsProperty('elevation', elevation, defaultValue: null))
      ..add(DiagnosticsProperty('shadows', shadows, defaultValue: null))
      ..add(
        DiagnosticsProperty(
          'indicatorShape',
          indicatorShape,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'indicatorPosition',
          indicatorPosition,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'indicatorRadius',
          indicatorRadius,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'indicatorThickness',
          indicatorThickness,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'indicatorWidth',
          indicatorWidth,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty(
          'indicatorPadding',
          indicatorPadding,
          defaultValue: null,
        ),
      )
      ..add(DiagnosticsProperty('glass', glass, defaultValue: null))
      ..add(DiagnosticsProperty('badgeSize', badgeSize, defaultValue: null))
      ..add(DiagnosticsProperty('avatarSize', avatarSize, defaultValue: null))
      ..add(DiagnosticsProperty('avatarShape', avatarShape, defaultValue: null))
      ..add(DiagnosticsProperty('ringWidth', ringWidth, defaultValue: null))
      ..add(
        DiagnosticsProperty(
          'separatorWidth',
          separatorWidth,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty('lineThickness', lineThickness, defaultValue: null),
      )
      ..add(DiagnosticsProperty('nodeSize', nodeSize, defaultValue: null));
  }
}
