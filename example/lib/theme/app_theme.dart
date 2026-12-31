import 'package:material_ui/material_ui.dart';

/// The colours to choose from.
const seeds = {
  'Indigo': Color(0xFF4F46E5),
  'Teal': Color(0xFF0F766E),
  'Rose': Color(0xFFBE185D),
  'Orange': Color(0xFFC2410C),
  'Slate': Color(0xFF334155),
};

/// Light or dark, and the main colour.
class AppSettings extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  Color _seed = seeds.values.first;

  ThemeMode get mode => _mode;
  set mode(ThemeMode value) {
    _mode = value;
    notifyListeners();
  }

  Color get seed => _seed;
  set seed(Color value) {
    _seed = value;
    notifyListeners();
  }
}

class AppSettingsScope extends InheritedNotifier<AppSettings> {
  const AppSettingsScope({
    super.key,
    required AppSettings super.notifier,
    required super.child,
  });

  static AppSettings of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppSettingsScope>()!.notifier!;
}

ThemeData appTheme(Color seed, Brightness brightness, [String? fontFamily]) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: seed,
    brightness: brightness,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  );
  final page = dark ? const Color(0xFF0E0F13) : const Color(0xFFF6F7FA);
  return ThemeData(
    colorScheme: scheme,
    fontFamily: fontFamily,
    scaffoldBackgroundColor: page,
    appBarTheme: AppBarTheme(
      backgroundColor: page,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: dark ? const Color(0xFF17181E) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: dark ? const Color(0xFF262832) : const Color(0xFFE6E8EE),
        ),
      ),
    ),
  );
}
