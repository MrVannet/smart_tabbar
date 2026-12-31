import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:material_ui/material_ui.dart';

/// White or black, whichever is easy to read on [background].
Color readableOn(Color background) {
  final luminance = background.computeLuminance() + 0.05;
  // White looks better on saturated colours, so it wins when it is good enough.
  if (1.05 / luminance >= 4.5) return const Color(0xFFFFFFFF);
  const soft = Color(0xFF101014);
  return luminance / (soft.computeLuminance() + 0.05) >= 4.5
      ? soft
      : const Color(0xFF000000);
}

/// [wanted], unless it is hard to read on [background].
///
/// The container colours of some scheme variants have too little contrast.
Color legibleOn(Color background, Color wanted) {
  final a = background.computeLuminance() + 0.05;
  final b = wanted.computeLuminance() + 0.05;
  return (a > b ? a / b : b / a) >= 6 ? wanted : readableOn(background);
}

final _schemes = <(Color, Brightness), ColorScheme>{};

/// The colours of the app: from the Material theme, or in an app without one
/// from the Cupertino theme.
ColorScheme schemeOf(BuildContext context) {
  if (context.findAncestorWidgetOfExactType<Theme>() != null) {
    return Theme.of(context).colorScheme;
  }
  final key = (
    CupertinoTheme.of(context).primaryColor.withValues(),
    CupertinoTheme.brightnessOf(context),
  );
  // Making a scheme from a seed is slow.
  if (_schemes.length > 8) _schemes.clear();
  return _schemes[key] ??= ColorScheme.fromSeed(
    seedColor: key.$1,
    brightness: key.$2,
    primary: key.$1,
    onPrimary: readableOn(key.$1),
  );
}
