import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import '../theme/app_theme.dart';
import 'gallery_screen.dart';
import 'playground_screen.dart';
import 'recipes_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    initialIndex: initialIndex,
    child: Scaffold(
      appBar: AppBar(
        title: const Text(
          'smart_tabbar',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: const [ThemeActions(), SizedBox(width: 8)],
        bottom: const SmartTabBar(
          style: SmartTabStyle.minimalUnderline,
          tabs: [
            SmartTab(label: 'Gallery'),
            SmartTab(label: 'Playground'),
            SmartTab(label: 'Recipes'),
          ],
        ),
      ),
      body: const TabBarView(
        children: [GalleryScreen(), PlaygroundScreen(), RecipesScreen()],
      ),
    ),
  );
}

/// Changes the colour and the brightness of the app.
class ThemeActions extends StatelessWidget {
  const ThemeActions({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppSettingsScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        PopupMenuButton<Color>(
          tooltip: 'App colour',
          icon: const Icon(Icons.palette_outlined),
          initialValue: settings.seed,
          onSelected: (color) => settings.seed = color,
          itemBuilder: (context) => [
            for (final MapEntry(:key, :value) in seeds.entries)
              PopupMenuItem(
                value: value,
                child: Row(
                  spacing: 12,
                  children: [
                    CircleAvatar(radius: 9, backgroundColor: value),
                    Text(key),
                  ],
                ),
              ),
          ],
        ),
        IconButton(
          tooltip: dark ? 'Light mode' : 'Dark mode',
          onPressed: () =>
              settings.mode = dark ? ThemeMode.light : ThemeMode.dark,
          icon: Icon(
            dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
      ],
    );
  }
}
