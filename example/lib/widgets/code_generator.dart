import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';

/// What the playground can change.
@immutable
class BarConfig {
  const BarConfig({
    this.style = SmartTabStyle.liquidGlass,
    this.animation,
    this.count = 3,
    this.height,
    this.radius,
    this.color,
    this.durationMs = 380,
    this.intensity = 1,
    this.blur = 18,
    this.opacity = 0.32,
    this.haptics = false,
    this.badges = true,
    this.icons = true,
  });

  final SmartTabStyle style;
  final SmartTabAnimation? animation;
  final int count;
  final double? height;
  final double? radius;
  final Color? color;
  final int durationMs;
  final double intensity;
  final double blur;
  final double opacity;
  final bool haptics;
  final bool badges;
  final bool icons;

  /// A copy. [animation], [height], [radius] and [color] can be set to null.
  BarConfig copyWith({
    SmartTabStyle? style,
    SmartTabAnimation? Function()? animation,
    int? count,
    double? Function()? height,
    double? Function()? radius,
    Color? Function()? color,
    int? durationMs,
    double? intensity,
    double? blur,
    double? opacity,
    bool? haptics,
    bool? badges,
    bool? icons,
  }) => BarConfig(
    style: style ?? this.style,
    animation: animation == null ? this.animation : animation(),
    count: count ?? this.count,
    height: height == null ? this.height : height(),
    radius: radius == null ? this.radius : radius(),
    color: color == null ? this.color : color(),
    durationMs: durationMs ?? this.durationMs,
    intensity: intensity ?? this.intensity,
    blur: blur ?? this.blur,
    opacity: opacity ?? this.opacity,
    haptics: haptics ?? this.haptics,
    badges: badges ?? this.badges,
    icons: icons ?? this.icons,
  );

  static const _tabs = [
    ('Overview', Icons.dashboard_outlined, 'dashboard_outlined', 0),
    ('Activity', Icons.analytics_outlined, 'analytics_outlined', 5),
    ('Details', Icons.info_outline, 'info_outline', 0),
    ('Files', Icons.folder_outlined, 'folder_outlined', 0),
    ('Members', Icons.group_outlined, 'group_outlined', 12),
    ('Reports', Icons.bar_chart, 'bar_chart', 0),
    ('Settings', Icons.settings_outlined, 'settings_outlined', 0),
    ('History', Icons.history, 'history', 0),
  ];

  static final int maxCount = _tabs.length;

  List<SmartTab> get tabs => [
    for (final (label, icon, _, count) in _tabs.take(count))
      SmartTab(
        label: label,
        icon: icons ? icon : null,
        badgeCount: badges && count > 0 ? count : null,
      ),
  ];

  bool get isGlass => style == SmartTabStyle.liquidGlass;

  SmartTabMotion get motion => SmartTabMotion(
    duration: Duration(milliseconds: durationMs),
    intensity: intensity,
  );

  SmartTabThemeData get theme => SmartTabThemeData(
    indicatorColor: color,
    glass: isGlass ? SmartGlassConfig(blur: blur, opacity: opacity) : null,
  );

  /// The code that makes this bar.
  String get code {
    String number(double value) =>
        value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    final motion = [
      if (durationMs != 380) 'duration: Duration(milliseconds: $durationMs),',
      if (intensity != 1) 'intensity: ${number(intensity)},',
    ];
    final glass = [
      if (isGlass && blur != 18) 'blur: ${number(blur)},',
      if (isGlass && opacity != 0.32) 'opacity: ${number(opacity)},',
    ];
    final lines = [
      'SmartTabBar(',
      '  style: SmartTabStyle.${style.name},',
      if (animation case final animation?)
        '  animation: SmartTabAnimation.${animation.name},',
      if (motion.isNotEmpty) ...[
        '  motion: const SmartTabMotion(',
        for (final line in motion) '    $line',
        '  ),',
      ],
      if (height case final height?) '  height: ${number(height)},',
      if (radius case final radius?) '  borderRadius: ${number(radius)},',
      if (haptics) '  enableHapticFeedback: true,',
      if (color != null || glass.isNotEmpty) ...[
        '  theme: const SmartTabThemeData(',
        if (color case final color?)
          '    indicatorColor: Color(0x'
              '${color.toARGB32().toRadixString(16).toUpperCase()}),',
        if (glass.isNotEmpty) ...[
          '    glass: SmartGlassConfig(',
          for (final line in glass) '      $line',
          '    ),',
        ],
        '  ),',
      ],
      '  tabs: const [',
      for (final (label, _, icon, count) in _tabs.take(count)) ...[
        '    SmartTab(',
        "      label: '$label',",
        if (icons) '      icon: Icons.$icon,',
        if (badges && count > 0) '      badgeCount: $count,',
        '    ),',
      ],
      '  ],',
      "  onChanged: (index) => debugPrint('Selected tab: \$index'),",
      ')',
    ];
    return lines.join('\n');
  }
}
