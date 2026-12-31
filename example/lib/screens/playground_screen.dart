import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

import '../samples.dart';
import '../theme/app_theme.dart';
import '../widgets/code_generator.dart';
import '../widgets/common.dart';
import 'gallery_screen.dart';

/// Every setting, with the code for the result.
class PlaygroundScreen extends StatefulWidget {
  const PlaygroundScreen({super.key});

  @override
  State<PlaygroundScreen> createState() => _PlaygroundScreenState();
}

class _PlaygroundScreenState extends State<PlaygroundScreen>
    with AutomaticKeepAliveClientMixin {
  BarConfig _config = const BarConfig();

  @override
  bool get wantKeepAlive => true;

  void _set(BarConfig config) => setState(() => _config = config);

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final config = _config;
    final preview = Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 190,
        child: GlassBackdrop(
          child: ColoredBox(
            // Only glass needs the colourful background.
            color: config.isGlass
                ? Colors.transparent
                : Theme.of(context).cardTheme.color!,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                child: OwnTabs(
                  length: config.count,
                  builder: (controller) => SmartTabBar(
                    controller: controller,
                    style: config.style,
                    animation: config.animation,
                    motion: config.motion,
                    height: config.height,
                    borderRadius: config.radius,
                    enableHapticFeedback: config.haptics,
                    theme: config.theme,
                    tabs: config.tabs,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final controls = _Controls(config: config, onChanged: _set);
    final code = CodeView(config.code);
    return LayoutBuilder(
      builder: (context, constraints) => constraints.maxWidth < 840
          ? Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: preview,
                ),
                Expanded(
                  child: PageBody(
                    child: Column(spacing: 16, children: [controls, code]),
                  ),
                ),
              ],
            )
          : PageBody(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 16,
                children: [
                  Expanded(
                    flex: 3,
                    child: Column(spacing: 16, children: [preview, code]),
                  ),
                  Expanded(flex: 2, child: controls),
                ],
              ),
            ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.config, required this.onChanged});

  final BarConfig config;
  final ValueChanged<BarConfig> onChanged;

  @override
  Widget build(BuildContext context) => Section(
    title: 'Settings',
    trailing: TextButton(
      onPressed: () => onChanged(BarConfig(style: config.style)),
      child: const Text('Reset'),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<SmartTabStyle>(
          initialValue: config.style,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Style'),
          items: [
            for (final style in SmartTabStyle.values)
              DropdownMenuItem(value: style, child: Text(describe(style).$1)),
          ],
          onChanged: (style) => onChanged(config.copyWith(style: style)),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<SmartTabAnimation?>(
          key: ValueKey(config.animation),
          initialValue: config.animation,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Animation'),
          items: [
            const DropdownMenuItem(child: Text('Default of the style')),
            for (final animation in SmartTabAnimation.values)
              DropdownMenuItem(value: animation, child: Text(animation.name)),
          ],
          onChanged: (animation) =>
              onChanged(config.copyWith(animation: () => animation)),
        ),
        const SizedBox(height: 16),
        Text('Colour', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Theme'),
              selected: config.color == null,
              onSelected: (_) => onChanged(config.copyWith(color: () => null)),
            ),
            for (final MapEntry(:key, :value) in seeds.entries)
              ChoiceChip(
                avatar: CircleAvatar(backgroundColor: value),
                label: Text(key),
                selected: config.color == value,
                showCheckmark: false,
                onSelected: (_) =>
                    onChanged(config.copyWith(color: () => value)),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _Slide(
          label: 'Tabs',
          value: config.count.toDouble(),
          min: 1,
          max: BarConfig.maxCount.toDouble(),
          divisions: BarConfig.maxCount - 1,
          onChanged: (v) => onChanged(config.copyWith(count: v.round())),
        ),
        _Slide(
          label: 'Height',
          value: config.height,
          fallback: 56,
          min: 40,
          max: 120,
          onChanged: (v) =>
              onChanged(config.copyWith(height: () => v.roundToDouble())),
        ),
        _Slide(
          label: 'Border radius',
          value: config.radius,
          fallback: 28,
          min: 0,
          max: 40,
          onChanged: (v) =>
              onChanged(config.copyWith(radius: () => v.roundToDouble())),
        ),
        _Slide(
          label: 'Duration',
          unit: ' ms',
          value: config.durationMs.toDouble(),
          min: 100,
          max: 2000,
          divisions: 95,
          onChanged: (v) => onChanged(config.copyWith(durationMs: v.round())),
        ),
        _Slide(
          label: 'Intensity',
          value: config.intensity,
          min: 0,
          max: 2,
          divisions: 20,
          digits: 1,
          onChanged: (v) => onChanged(config.copyWith(intensity: v)),
        ),
        if (config.isGlass) ...[
          _Slide(
            label: 'Glass blur',
            value: config.blur,
            min: 0,
            max: 40,
            divisions: 40,
            onChanged: (v) => onChanged(config.copyWith(blur: v)),
          ),
          _Slide(
            label: 'Glass opacity',
            value: config.opacity,
            min: 0,
            max: 1,
            digits: 2,
            onChanged: (v) => onChanged(config.copyWith(opacity: v)),
          ),
        ],
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Icons'),
          value: config.icons,
          onChanged: (v) => onChanged(config.copyWith(icons: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Badges'),
          value: config.badges,
          onChanged: (v) => onChanged(config.copyWith(badges: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Haptic feedback'),
          value: config.haptics,
          onChanged: (v) => onChanged(config.copyWith(haptics: v)),
        ),
      ],
    ),
  );
}

class _Slide extends StatelessWidget {
  const _Slide({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.fallback,
    this.divisions,
    this.digits = 0,
    this.unit = '',
  });

  final String label;

  /// Null while the style decides.
  final double? value;
  final double? fallback;
  final double min;
  final double max;
  final int? divisions;
  final int digits;
  final String unit;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final text = value == null
        ? 'default'
        : '${value!.toStringAsFixed(digits)}$unit';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.labelLarge),
            ),
            Text(text),
          ],
        ),
        Slider(
          value: (value ?? fallback ?? min).clamp(min, max),
          min: min,
          max: max,
          divisions: divisions,
          semanticFormatterCallback: (v) =>
              '$label ${v.toStringAsFixed(digits)}$unit',
          onChanged: onChanged,
        ),
      ],
    );
  }
}
