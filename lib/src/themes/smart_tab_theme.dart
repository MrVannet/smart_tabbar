import 'package:material_ui/material_ui.dart';

import 'smart_tab_theme_data.dart';

/// Gives every tab bar below it the same look.
class SmartTabTheme extends InheritedTheme {
  /// Creates a theme for [child].
  const SmartTabTheme({super.key, required this.data, required super.child});

  /// The look. It is used on top of the one in [ThemeData.extensions].
  final SmartTabThemeData data;

  /// The look at [context]: the extension of the app theme with the nearest
  /// [SmartTabTheme] on top.
  static SmartTabThemeData of(BuildContext context) {
    final app =
        Theme.of(context).extension<SmartTabThemeData>() ??
        const SmartTabThemeData();
    return app.merge(
      context.dependOnInheritedWidgetOfExactType<SmartTabTheme>()?.data,
    );
  }

  @override
  Widget wrap(BuildContext context, Widget child) =>
      SmartTabTheme(data: data, child: child);

  @override
  bool updateShouldNotify(SmartTabTheme oldWidget) => data != oldWidget.data;
}
