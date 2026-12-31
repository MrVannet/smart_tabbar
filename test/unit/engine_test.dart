import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_tabbar/smart_tabbar.dart';
import 'package:smart_tabbar/src/animations/smart_tab_engine.dart';
import 'package:smart_tabbar/src/styles/smart_tab_style_delegate.dart';
import 'package:smart_tabbar/src/styles/smart_tab_styles.dart';
import 'package:smart_tabbar/src/utils/glass_quality_monitor.dart';
import 'package:smart_tabbar/src/utils/smart_tab_colors.dart';
import 'package:smart_tabbar/src/utils/smart_tab_geometry.dart';
import 'package:smart_tabbar/src/widgets/smart_tab_avatar.dart';

const rects = [
  Rect.fromLTWH(0, 0, 100, 40),
  Rect.fromLTWH(100, 0, 60, 40),
  Rect.fromLTWH(160, 0, 100, 40),
];

void main() {
  SmartIndicatorFrame frame(
    SmartTabAnimation animation,
    double position, {
    double from = 0,
    double to = 1,
    double intensity = 1,
  }) => SmartTabEngine(
    animation: animation,
    motion: SmartTabMotion(intensity: intensity),
  ).frame(rects, position: position, from: from, to: to);

  group('geometry', () {
    test('is between two tabs', () {
      expect(
        SmartTabGeometry.rectAt(rects, 0.5),
        const Rect.fromLTRB(50, 0, 130, 40),
      );
      expect(SmartTabGeometry.rectAt(rects, 2), rects[2]);
    });

    test('is pressed together beyond the ends and stays inside', () {
      final before = SmartTabGeometry.rectAt(rects, -0.2);
      expect(before.left, 0);
      expect(before.right, lessThan(100));
      final after = SmartTabGeometry.rectAt(rects, 2.2);
      expect(after.right, 260);
      expect(after.left, greaterThan(160));
    });

    test('works with no tab and with one', () {
      expect(SmartTabGeometry.rectAt(const [], 0), Rect.zero);
      final one = SmartTabGeometry.rectAt([rects.first], 0.2);
      expect(one.width, lessThanOrEqualTo(100));
    });
  });

  group('animations', () {
    test('every animation starts and ends exactly on a tab', () {
      for (final animation in SmartTabAnimation.values) {
        for (final intensity in [0.0, 1.0, 2.0]) {
          for (final (position, rect) in [(0.0, rects[0]), (1.0, rects[1])]) {
            final result = frame(animation, position, intensity: intensity);
            final reason = '$animation $intensity at $position';
            expect(result.rect.left, closeTo(rect.left, 0.01), reason: reason);
            expect(
              result.rect.width,
              closeTo(rect.width, 0.01),
              reason: reason,
            );
            expect(result.opacity, closeTo(1, 0.01), reason: reason);
          }
        }
      }
    });

    test('elastic is wider and lower on the way', () {
      final result = frame(SmartTabAnimation.elastic, 0.5);
      expect(result.rect.width, greaterThan(80));
      expect(result.rect.height, lessThan(40));
    });

    test('liquid runs ahead at the front, in both directions', () {
      final right = frame(SmartTabAnimation.liquidMorph, 0.5);
      expect(right.rect.width, greaterThan(100));
      expect(right.waist, greaterThan(0));
      final left = frame(SmartTabAnimation.liquidMorph, 0.5, from: 1, to: 0);
      expect(left.rect.width, greaterThan(100));
    });

    test('fade stays in place', () {
      expect(frame(SmartTabAnimation.fade, 0.2).rect, rects[0]);
      expect(frame(SmartTabAnimation.fade, 0.8).rect, rects[1]);
      expect(frame(SmartTabAnimation.fade, 0.5).opacity, 0);
    });

    test('scale gets smaller on the way', () {
      final rect = frame(SmartTabAnimation.scale, 0.3).rect;
      expect(rect.width, lessThan(100));
      expect(rect.center, rects[0].center);
    });

    test('magnetic stays near a tab while a finger moves', () {
      const engine = SmartTabEngine(animation: SmartTabAnimation.magnetic);
      expect(engine.follow(0.2), lessThan(0.1));
      expect(engine.follow(0.8), greaterThan(0.9));
      expect(engine.follow(3), 3);
    });

    test('nothing moves when it is off, reduced or without duration', () {
      for (final engine in const [
        SmartTabEngine(animation: SmartTabAnimation.none),
        SmartTabEngine(animation: SmartTabAnimation.spring, reduced: true),
        SmartTabEngine(
          animation: SmartTabAnimation.spring,
          motion: SmartTabMotion(enabled: false),
        ),
        SmartTabEngine(
          animation: SmartTabAnimation.spring,
          motion: SmartTabMotion(duration: Duration.zero),
        ),
      ]) {
        expect(engine.isStill, isTrue);
        expect(engine.follow(0.6), 1);
        expect(
          engine.itemMotion(
            index: 0,
            progress: 0.5,
            position: 0.5,
            pulse: 0.5,
            rtl: false,
          ),
          const SmartTabItemMotion(),
        );
      }
    });
  });

  group('models', () {
    test('badge text', () {
      String? text({int? count, String? label}) =>
          SmartTab(label: 'A', badgeCount: count, badgeLabel: label).badgeText;
      expect(text(), isNull);
      expect(text(count: 0), isNull);
      expect(text(count: 99), '99');
      expect(text(count: 100), '99+');
      expect(text(count: 3, label: 'New'), 'New');
    });

    test('a tab needs content and no negative number', () {
      expect(SmartTab.new, throwsAssertionError);
      expect(() => SmartTab(label: 'A', badgeCount: -1), throwsAssertionError);
    });

    test('screen readers get label, subtitle and badge', () {
      const tab = SmartTab(label: 'Pro', subtitle: r'$9', badgeCount: 2);
      expect(tab.effectiveSemanticLabel, r'Pro, $9, 2');
      expect(
        tab.copyWith(semanticLabel: 'Pro plan').effectiveSemanticLabel,
        'Pro plan',
      );
    });

    test('initials', () {
      expect(initialsOf('Dara Kim Sok'), 'DK');
      expect(initialsOf('  sophea '), 'S');
      expect(initialsOf(''), '');
    });

    test('motion and glass copy and compare', () {
      const motion = SmartTabMotion();
      expect(motion.copyWith(), motion);
      expect(motion.copyWith(intensity: 2), isNot(motion));
      const glass = SmartGlassConfig(tint: Colors.red);
      expect(glass.copyWith(), glass);
      expect(glass.copyWith().hashCode, glass.hashCode);
      expect(glass.copyWith(blur: 3).blur, 3);
      expect(SmartGlassConfig.lerp(null, glass, 0.6), glass);
    });
  });

  group('theme', () {
    const a = SmartTabThemeData(
      height: 40,
      indicatorColor: Color(0xFF000000),
      gradientColors: [Colors.red, Colors.blue],
      labelStyle: TextStyle(fontSize: 10),
      padding: EdgeInsets.all(2),
      glass: SmartGlassConfig(blur: 10),
    );
    const b = SmartTabThemeData(
      height: 60,
      indicatorColor: Color(0xFFFFFFFF),
      labelStyle: TextStyle(fontSize: 20),
      padding: EdgeInsets.all(4),
      glass: SmartGlassConfig(blur: 20),
      borderRadius: 8,
    );

    test('copies, compares and merges', () {
      expect(a.copyWith(), a);
      expect(a.copyWith().hashCode, a.hashCode);
      expect(a, isNot(b));
      expect(a.merge(null), a);
      final merged = a.merge(b);
      expect(merged.height, 60);
      expect(merged.borderRadius, 8);
      expect(merged.gradientColors, a.gradientColors);
    });

    test('goes from one look to another', () {
      final half = a.lerp(b, 0.5);
      expect(half.height, 50);
      expect(half.labelStyle!.fontSize, 15);
      expect(half.padding, const EdgeInsets.all(3));
      expect(half.glass!.blur, 15);
      expect(half.borderRadius, 8);
      expect(a.lerp(b, 0.4).borderRadius, isNull);
      expect(a.lerp(null, 0.5), a);
    });

    test('describes what is set', () {
      final builder = DiagnosticPropertiesBuilder();
      b.debugFillProperties(builder);
      expect(
        builder.properties.where((p) => p.level.index >= 2).map((p) => p.name),
        contains('height'),
      );
    });
  });

  test('readableOn finds enough contrast on every colour', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + 0.05;
      final y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    for (final color in Colors.primaries) {
      expect(contrast(color, readableOn(color)), greaterThanOrEqualTo(4.5));
    }
  });

  test('container labels are readable with every kind of scheme', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + 0.05;
      final y = b.computeLuminance() + 0.05;
      return x > y ? x / y : y / x;
    }

    for (final variant in DynamicSchemeVariant.values) {
      for (final brightness in Brightness.values) {
        for (final style in SmartTabStyle.values) {
          final data = delegateOf(style).defaults(
            SmartTabStyleInput(
              scheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF4F46E5),
                brightness: brightness,
                dynamicSchemeVariant: variant,
              ),
              textStyle: const TextStyle(),
              overrides: const SmartTabThemeData(),
              highContrast: false,
            ),
          );
          final pairs = [
            if (const {
              SmartTabStyle.card,
              SmartTabStyle.segmentedButton,
              SmartTabStyle.floatingPill,
            }.contains(style))
              (data.selectedColor!, data.indicatorColor!),
            if (style == SmartTabStyle.materialExpressive)
              (data.unselectedColor!, data.backgroundColor!),
            if (style == SmartTabStyle.avatar)
              (data.unselectedIconColor!, data.backgroundColor!),
          ];
          for (final (front, back) in pairs) {
            expect(
              contrast(front, back),
              greaterThanOrEqualTo(4.5),
              reason: '$variant $brightness $style',
            );
          }
        }
      }
    }
  });

  test('glass stops blurring when most frames are slow', () {
    final monitor = GlassQualityMonitor();
    addTearDown(monitor.dispose);
    void add(int count, int ms) {
      for (var i = 0; i < count; i++) {
        monitor.addRasterTime(Duration(milliseconds: ms));
      }
    }

    add(200, 5);
    add(30, 30);
    expect(monitor.value, isTrue);
    add(1, 30);
    expect(monitor.value, isFalse);
    add(200, 5);
    expect(monitor.value, isFalse);
  });
}
