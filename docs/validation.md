# Validation of 0.1.0

Run on 31 December 2026 with Flutter 3.47.5 on an Apple M4 with macOS 27.2.

## Checks

| Check | Result |
| --- | --- |
| `dart format .` | No changes |
| `flutter analyze`, package and example | No issues |
| Unit and widget tests | 92 pass, line coverage 97% |
| Golden tests | 43 pass: every style in light and dark, every animation on its way, Khmer right to left, high contrast, large text |
| Example app tests | 8 pass, on screens 320, 800 and 1400 wide |
| Code in the README | 8 blocks compile |
| Integration tests, iPhone 17 simulator, iOS 27.2 | 2 pass: every style with taps and swipes |
| `dart pub publish --dry-run` | No warnings |
| [CI on `main`](https://github.com/MrVannet/smart_tabbar/actions/runs/52940210664) | All 9 jobs pass |

## Builds of the example

| Platform | Result |
| --- | --- |
| Android, debug APK, and release APK in CI | Builds |
| iOS, simulator | Builds and runs |
| iOS, release without signing, in CI | Builds |
| macOS, release and profile | Builds and runs |
| Web, release | Builds |
| Windows, release, in CI | Builds, not run |
| Linux, release, in CI | Builds, not run |

## Frame times

Milliseconds in profile mode on macOS, for five selections with a page of
content below. A frame has 16.7 ms at 60 Hz and 8.3 ms at 120 Hz.

| Style | Frames | Build avg / 90% / worst | Raster avg / 90% / worst |
| --- | ---: | ---: | ---: |
| liquidGlass | 167 | 1.0 / 1.6 / 2.3 | 2.1 / 2.9 / 4.3 |
| floatingPill | 166 | 0.9 / 1.6 / 1.9 | 1.2 / 1.6 / 3.5 |
| materialExpressive | 172 | 0.9 / 1.5 / 3.3 | 1.1 / 1.4 / 3.2 |
| minimalUnderline | 166 | 0.9 / 1.3 / 1.6 | 1.2 / 1.4 / 2.1 |
| gradient | 166 | 1.1 / 1.7 / 2.0 | 1.4 / 1.6 / 1.9 |
| outlined | 160 | 0.8 / 1.3 / 1.9 | 1.1 / 1.4 / 1.7 |
| softUI | 168 | 1.1 / 1.6 / 2.1 | 1.9 / 2.4 / 3.4 |
| scrollableChips | 168 | 1.1 / 1.5 / 2.1 | 1.4 / 1.6 / 3.7 |
| iconBadge | 166 | 1.2 / 1.7 / 2.1 | 1.3 / 1.5 / 4.0 |
| segmentedButton | 167 | 0.9 / 1.3 / 1.8 | 1.2 / 1.4 / 1.8 |
| avatar | 162 | 1.0 / 1.8 / 2.5 | 2.1 / 2.1 / 119.6 |
| card | 166 | 1.0 / 1.6 / 2.2 | 1.3 / 1.9 / 5.1 |
| connected | 167 | 1.0 / 1.5 / 1.9 | 1.2 / 1.4 / 2.0 |

In this run, one raster frame of `avatar` took 119.6 ms. It did not happen again
in three more runs of that style, where the worst frames took 3.2, 3.5 and
5.3 ms.

## Not checked

- The example running on Windows and Linux. CI only builds it there.
- Phones and tablets. Frame times there, above all of Liquid Glass on older
  Android phones, are not known.
- Haptic feedback on a real device. Tests only check that it is requested.
- VoiceOver and TalkBack by ear. Tests check what the app reports to them.
- The looks against the reference image of the specification, which was not
  available. The styles follow its text.
