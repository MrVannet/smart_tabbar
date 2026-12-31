# smart_tabbar

Modern tabs. Fluid motion. Unlimited customization.

Tab bars for Flutter in 13 styles, from Liquid Glass to connected steps, with 13
animations, badges and theming. They work with `TabController`,
`DefaultTabController` and `TabBarView`, like the tab bar you know.

<img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/overview.png" width="560" alt="All 13 styles in light and dark mode">

Every picture here is rendered from the [example app](example).

## Features

- One widget for every style. Change style, animation and theme while running.
- The selection follows the finger while pages are swiped.
- Tabs that share the width when they fit, and scroll when they do not.
- Icons, pictures, badges, dots, disabled tabs, and your own widgets.
- Mouse, keyboard and screen readers, high contrast, reduced motion, large text,
  right to left, and tall scripts such as Khmer.
- No dependencies outside of Flutter's own Material and Cupertino libraries.

## Install

Requires Flutter 3.47 or later.

```bash
flutter pub add smart_tabbar material_ui
```

The package uses [`material_ui`](https://pub.dev/packages/material_ui), the
Material library of Flutter since version 3.50. `TabController` and `TabBarView`
must come from there, too: the ones from `package:flutter/material.dart` are
other classes. To move an app over, run
`dart fix --apply --code=migrate_design_widgets`.

## Quick start

```dart
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

class ProjectPage extends StatelessWidget {
  const ProjectPage({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 3,
    child: Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SmartTabBar(
              style: SmartTabStyle.floatingPill,
              tabs: const [
                SmartTab(label: 'Overview', icon: Icons.dashboard_outlined),
                SmartTab(label: 'Activity', badgeCount: 5),
                SmartTab(label: 'Details'),
              ],
              onChanged: (index) => debugPrint('Selected tab: $index'),
            ),
            const Expanded(
              child: TabBarView(
                children: [Text('Overview'), Text('Activity'), Text('Details')],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
```

## Styles

| `SmartTabStyle` | Light | Dark |
| --- | --- | --- |
| `liquidGlass` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/liquidGlass.png" width="280" alt="Liquid Glass, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/liquidGlass_dark.png" width="280" alt="Liquid Glass, dark"> |
| `floatingPill` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/floatingPill.png" width="280" alt="Floating Pill, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/floatingPill_dark.png" width="280" alt="Floating Pill, dark"> |
| `materialExpressive` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/materialExpressive.png" width="280" alt="Material 3 Expressive, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/materialExpressive_dark.png" width="280" alt="Material 3 Expressive, dark"> |
| `minimalUnderline` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/minimalUnderline.png" width="280" alt="Minimal Underline, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/minimalUnderline_dark.png" width="280" alt="Minimal Underline, dark"> |
| `gradient` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/gradient.png" width="280" alt="Gradient, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/gradient_dark.png" width="280" alt="Gradient, dark"> |
| `outlined` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/outlined.png" width="280" alt="Outlined, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/outlined_dark.png" width="280" alt="Outlined, dark"> |
| `softUI` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/softUI.png" width="280" alt="Soft UI, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/softUI_dark.png" width="280" alt="Soft UI, dark"> |
| `scrollableChips` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/scrollableChips.png" width="280" alt="Scrollable Chips, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/scrollableChips_dark.png" width="280" alt="Scrollable Chips, dark"> |
| `iconBadge` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/iconBadge.png" width="280" alt="Icon & Badge, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/iconBadge_dark.png" width="280" alt="Icon & Badge, dark"> |
| `segmentedButton` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/segmentedButton.png" width="280" alt="Segmented Button, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/segmentedButton_dark.png" width="280" alt="Segmented Button, dark"> |
| `avatar` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/avatar.png" width="280" alt="Avatar, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/avatar_dark.png" width="280" alt="Avatar, dark"> |
| `card` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/card.png" width="280" alt="Card, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/card_dark.png" width="280" alt="Card, dark"> |
| `connected` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/connected.png" width="280" alt="Connected, light"> | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/connected_dark.png" width="280" alt="Connected, dark"> |

In motion:

<p>
  <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/liquidGlass.gif" width="280" alt="liquidGlass in motion">
  <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/materialExpressive.gif" width="280" alt="materialExpressive in motion">
  <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/avatar.gif" width="280" alt="avatar in motion">
  <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/styles/connected.gif" width="280" alt="connected in motion">
</p>

- **Liquid Glass** needs something behind it to blur, such as a picture.
- **Soft UI** looks best on a page in the colour of the bar.
- **Card** shows `SmartTab.subtitle`.
- **Avatar** shows `SmartTab.image`, or the icon or initials without one.
- **Connected** shows the steps before the selected one as done. Turn that off
  with `showProgress: false`, or give a step its own `SmartTab.progress`.

## Animations

Each style has its own default. Choose another one with `animation`.

| `SmartTabAnimation` | What it does | |
| --- | --- | --- |
| `slide` | Slides along `motion.curve` | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/slide.gif" width="260" alt="slide animation"> |
| `spring` | Swings a little past the tab | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/spring.gif" width="260" alt="spring animation"> |
| `elastic` | Stretches on the way | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/elastic.gif" width="260" alt="elastic animation"> |
| `liquidMorph` | Flows like a drop with a thin middle | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/liquidMorph.gif" width="260" alt="liquidMorph animation"> |
| `scale` | Shrinks, then grows on the new tab | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/scale.gif" width="260" alt="scale animation"> |
| `fade` | Fades out and in | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/fade.gif" width="260" alt="fade animation"> |
| `bounce` | Bounces, and the content hops | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/bounce.gif" width="260" alt="bounce animation"> |
| `ripple` | A ring spreads from the new tab | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/ripple.gif" width="260" alt="ripple animation"> |
| `magnetic` | Snaps over, and tabs lean towards it | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/magnetic.gif" width="260" alt="magnetic animation"> |
| `gradient` | Its colours change on the way | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/gradient.gif" width="260" alt="gradient animation"> |
| `glow` | Light around the indicator | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/glow.gif" width="260" alt="glow animation"> |
| `shimmer` | A reflection runs over it | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/shimmer.gif" width="260" alt="shimmer animation"> |
| `blur` | Soft edges while it moves | <img src="https://raw.githubusercontent.com/MrVannet/smart_tabbar/main/screenshots/animations/blur.gif" width="260" alt="blur animation"> |
| `none` | Jumps | |

```dart
SmartTabBar(
  style: SmartTabStyle.gradient,
  animation: SmartTabAnimation.elastic,
  motion: const SmartTabMotion(
    duration: Duration(milliseconds: 500),
    intensity: 1.4, // From 0 to 2
  ),
  tabs: tabs,
)
```

`curve` applies to animations that do not run on a spring. `spring`, `elastic`
and `magnetic` do. Nothing moves with `enabled: false`, or when the user asked
the system for less motion.

The ring of avatars and the line between connected steps are part of their
styles and move with every animation.

## Controllers

Give a `TabController`, put a `DefaultTabController` above the bar, or use
neither and listen to `onChanged`. The bar never disposes your controller.

```dart
SmartTabBar(
  controller: tabController,
  enableHapticFeedback: true,
  tabs: tabs,
  onChanged: (index) {}, // Another tab, by tap, swipe, keyboard or controller
  onTap: (index) {}, // Every tap, also on the selected tab
)
```

The number of tabs must match the length of the controller. When tabs are added
or removed, change both in the same `setState`. With a `DefaultTabController`,
changing its `length` is enough.

State management of any kind works: rebuild the bar with new `tabs`, and call
`controller.animateTo` when the state changes.

In an app bar:

```dart
AppBar(
  title: const Text('Projects'),
  bottom: const SmartTabBar(
    style: SmartTabStyle.minimalUnderline,
    tabs: tabs,
  ),
)
```

## Tabs

```dart
const [
  SmartTab(label: 'Inbox', icon: Icons.inbox_outlined, badgeCount: 120), // 99+
  SmartTab(label: 'Chat', icon: Icons.chat_outlined, showDot: true),
  SmartTab(label: 'Beta', badgeLabel: 'New'),
  SmartTab(label: 'Locked', enabled: false),
  SmartTab(label: 'Dara Kim', image: NetworkImage('https://example.com/a.png')),
  SmartTab(semanticLabel: 'Flutter', child: FlutterLogo()),
];
```

A swipe that ends on a disabled tab goes on to the next one. To let it stay
there, set `skipDisabledTabs: false`.

`layout` decides how the tabs share the width: `auto`, `fixed` or `scrollable`.

## Look

Set only what you want to change. The rest comes from the style and the
`ColorScheme` of the app.

```dart
SmartTabBar(
  style: SmartTabStyle.liquidGlass,
  height: 60,
  borderRadius: 20,
  theme: const SmartTabThemeData(
    labelStyle: TextStyle(fontSize: 15),
    spacing: 4,
    glass: SmartGlassConfig(blur: 24, opacity: 0.4, tint: Color(0xFFEFF6FF)),
  ),
  tabs: tabs,
)
```

With `indicatorColor`, styles that put the label on the indicator choose a label
colour that is easy to read on it.

| Group | Values |
| --- | --- |
| Colours | `backgroundColor`, `selectedColor`, `unselectedColor`, `disabledColor`, `selectedIconColor`, `unselectedIconColor`, `indicatorColor`, `gradientColors`, `borderColor`, `shadowColor`, `focusColor` |
| Text and icons | `labelStyle`, `unselectedLabelStyle`, `iconSize`, `iconSpacing`, `iconPosition` |
| Size | `height`, `tabWidth`, `minTabWidth`, `maxTabWidth`, `padding`, `tabPadding`, `spacing` |
| Shape | `borderRadius`, `borderWidth`, `elevation`, `shadows` |
| Indicator | `indicatorShape`, `indicatorPosition`, `indicatorRadius`, `indicatorThickness`, `indicatorWidth`, `indicatorPadding` |
| Badge | `badgeColor`, `badgeTextColor`, `badgeSize` |
| Single styles | `glass`, `avatarSize`, `avatarShape`, `ringWidth`, `separatorColor`, `separatorWidth`, `lineColor`, `lineThickness`, `nodeSize` |

For the whole app, or for a part of it:

```dart
MaterialApp(
  theme: ThemeData(
    extensions: const [SmartTabThemeData(borderRadius: 16)],
  ),
  home: const SmartTabTheme(
    data: SmartTabThemeData(iconSize: 18),
    child: page,
  ),
)
```

`SmartTabBar.height` and `borderRadius` win over `SmartTabBar.theme`, then come
`SmartTabTheme`, the theme extension, and the style.

### Your own content and indicator

```dart
SmartTabBar(
  tabs: tabs,
  tabBuilder: (context, details, child) =>
      Transform.scale(scale: 1 + details.progress * 0.1, child: child),
  indicatorBuilder: (context, details) => const DecoratedBox(
    decoration: ShapeDecoration(color: Colors.amber, shape: StadiumBorder()),
  ),
)
```

`details.progress` goes from 0 to 1 while a tab gets selected. The indicator is
placed and moved for you.

## Accessibility

- Screen readers get the label, the badge, "Tab 1 of 3" and the selected state.
- The bar is one stop for the Tab key. Arrow keys, Home and End move the
  selection, Enter and Space select.
- With high contrast, glass is solid and outlines are stronger.
- Without a `height`, the bar gets higher for large text. With one, or in an app
  bar, text stops growing at what fits.

Labels on glass depend on what is behind it. Raise `glass.opacity` over busy
pictures.

## Platforms

Android, iOS, web, macOS, Windows and Linux. In a `CupertinoApp`, colours come
from its `CupertinoThemeData`.

## Performance

- A selection rebuilds only the tabs that change, and does not repaint the page.
- Blur is the expensive part of Liquid Glass. By default it is turned off when
  most frames take too long on a device. Choose with
  `SmartGlassConfig(quality: SmartGlassQuality.low)` or `.high`.
- Use one glass bar per screen, not one per list item.

[Measured frame times](https://github.com/MrVannet/smart_tabbar/blob/main/docs/validation.md)
are in the repository.

## Troubleshooting

**"The argument type 'TabController' can't be assigned"**: the controller comes
from `package:flutter/material.dart`. Import `package:material_ui/material_ui.dart`.

**The colours do not follow my theme**: the same reason. The theme must come from
`material_ui`, too.

**"The number of tabs does not match the TabController"**: see
[Controllers](#controllers).

**The glass is just white or grey**: there is nothing behind it. Put the bar and
the page in a `Stack`.

## Contributing

Issues and pull requests are welcome. See
[CONTRIBUTING.md](https://github.com/MrVannet/smart_tabbar/blob/main/CONTRIBUTING.md).

## License

MIT, by Vannet. See [LICENSE](LICENSE).
