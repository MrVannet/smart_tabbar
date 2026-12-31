# Contributing

Open an issue first for larger changes.

## Set up

```sh
flutter pub get
cd example && flutter pub get
```

## Check

```sh
dart format .
flutter analyze
flutter test
cd example && flutter test
```

Golden images are rendered on macOS. After a change to the look, run
`flutter test --tags golden --update-goldens` and look at the new images.

## Pictures

In `example`:

```sh
flutter test tool/screenshots_test.dart
flutter test tool/listing_picture_test.dart # The small picture on pub.dev
flutter test tool/gif_frames_test.dart && sh tool/make_gifs.sh # macOS
flutter test tool/check_docs_test.dart # Compiles the code in the docs
```

## How it is built

- `styles/` has one file per style: its default values and what it paints.
- `widgets/smart_tab_bar.dart` does everything that styles share: controller,
  focus, scrolling, size and semantics.
- `controllers/` moves the selection. `animations/` decides how it looks on the
  way.
