import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import '../samples.dart';
import '../widgets/common.dart';
import 'home_screen.dart';

/// One style with pages to swipe, every animation and its code.
class StyleScreen extends StatefulWidget {
  const StyleScreen({super.key, required this.style});

  final SmartTabStyle style;

  @override
  State<StyleScreen> createState() => _StyleScreenState();
}

class _StyleScreenState extends State<StyleScreen> {
  SmartTabAnimation? _animation;

  String get _code => [
    'DefaultTabController(',
    '  length: tabs.length,',
    '  child: Column(',
    '    children: [',
    '      SmartTabBar(',
    '        style: SmartTabStyle.${widget.style.name},',
    if (_animation case final animation?)
      '        animation: SmartTabAnimation.${animation.name},',
    '        tabs: tabs,',
    '      ),',
    '      Expanded(child: TabBarView(children: pages)),',
    '    ],',
    '  ),',
    ')',
  ].join('\n');

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final tabs = samplesFor(style);
    final (name, purpose) = describe(style);
    final theme = Theme.of(context);
    final glass = style == SmartTabStyle.liquidGlass;
    final demo = DefaultTabController(
      length: tabs.length,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
            child: SmartTabBar(style: style, animation: _animation, tabs: tabs),
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final tab in tabs)
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        Icon(
                          tab.icon ?? Icons.swipe_outlined,
                          size: 40,
                          color: theme.colorScheme.primary,
                        ),
                        Text(tab.label!, style: theme.textTheme.titleMedium),
                        const Text('Swipe to the side'),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: const [ThemeActions(), SizedBox(width: 8)],
      ),
      body: PageBody(
        maxWidth: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text(purpose, style: theme.textTheme.bodyLarge),
            Card(
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: 320,
                child: glass ? GlassBackdrop(child: demo) : demo,
              ),
            ),
            Section(
              title: 'Animation',
              subtitle: 'Each style starts with the one that suits it',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('default'),
                    selected: _animation == null,
                    onSelected: (_) => setState(() => _animation = null),
                  ),
                  for (final animation in SmartTabAnimation.values)
                    ChoiceChip(
                      label: Text(animation.name),
                      selected: _animation == animation,
                      onSelected: (_) => setState(() => _animation = animation),
                    ),
                ],
              ),
            ),
            CodeView(_code),
          ],
        ),
      ),
    );
  }
}
