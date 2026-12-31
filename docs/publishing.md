# Publishing

Nothing publishes by itself. CI only checks.

- [ ] `smart_tabbar` is still free: <https://pub.dev/packages/smart_tabbar>
- [ ] CI passes on `main`
- [ ] The version in `pubspec.yaml` and `CHANGELOG.md` is the same
- [ ] Everything is pushed to `main`: the README loads its pictures from there
- [ ] `dart pub publish --dry-run` shows no warnings and no unexpected files
- [ ] The example was tried on a real phone, with Liquid Glass and the haptics
- [ ] `dart pub publish`
- [ ] `git tag v0.0.1 && git push --tags`
- [ ] The page on pub.dev shows the pictures and the expected score
