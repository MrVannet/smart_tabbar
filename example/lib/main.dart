import 'package:material_ui/material_ui.dart';

import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const ShowcaseApp());

class ShowcaseApp extends StatefulWidget {
  const ShowcaseApp({super.key, this.fontFamily, this.home});

  /// For pictures, which must not depend on the fonts of the machine.
  final String? fontFamily;

  /// Shown instead of the home page. For pictures and tests.
  final Widget? home;

  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}

class _ShowcaseAppState extends State<ShowcaseApp> {
  final _settings = AppSettings();

  @override
  void dispose() {
    _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppSettingsScope(
    notifier: _settings,
    child: ListenableBuilder(
      listenable: _settings,
      builder: (context, _) => MaterialApp(
        title: 'smart_tabbar',
        debugShowCheckedModeBanner: false,
        themeMode: _settings.mode,
        theme: appTheme(_settings.seed, Brightness.light, widget.fontFamily),
        darkTheme: appTheme(_settings.seed, Brightness.dark, widget.fontFamily),
        home: widget.home ?? const HomeScreen(),
      ),
    ),
  );
}
