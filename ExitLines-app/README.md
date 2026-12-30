# Exit Lines

A calm puzzle game: a picture is packed with arrow lines; tap a line to slide it out.
A line hits another one in its way and costs a water drop.

## What is in the app

| Tab / screen | What it does |
|---|---|
| Home | Streak 🔥, coins and hints, daily gift, festival event, today's puzzle, Play |
| Levels | Every level in groups of ten, with stars; replay any cleared level |
| Create | Make a puzzle from a word, a library picture, a drawing or a photo; open a friend's code; My puzzles |
| Gaam | Village buildings bought with bricks; each gives a power in later puzzles |
| Album | A sticker for every picture solved |
| Shop | Free hint (ad or coins), hint packs, starter pack, Gaam Pass |

## Project layout

```
lib/
  engine/        Game logic in pure Dart (no Flutter). Fully covered by tests.
    shapes/      Shape bitmaps, catalog, which shape each level shows, custom shapes.
  core/          Theme, translations (English, Gujarati), services (sound, ads, notifications), widgets.
  features/      One folder per feature: game, home, levels, daily, events, create,
                 village, album, wallet, shop, settings, onboarding.
assets/          shapes.json, sounds, font, icon.
tool/            Developer scripts (not shipped in the app).
test/            Tests: engine/ for the logic, features/ for the app.
```

## Common tasks

| Task | Command |
|---|---|
| Run on a connected phone | `flutter run` |
| Build APKs to install | `flutter build apk --release --split-per-abi` (use `app-arm64-v8a-release.apk`) |
| Build for the Play Store | `flutter build appbundle --release` |
| Run the tests | `flutter test` |
| Check code style | `flutter analyze` and `dart format .` |
| Translations | Edit `lib/core/l10n/app_en.arb` and `app_gu.arb`, then `flutter gen-l10n` |
| Rebuild shapes after editing `ExitLines-frontend/shapes.js` | `dart run tool/bake_shapes/bake_shapes.dart` (needs Chrome) |
| Remake the sound effects | `dart run tool/make_sounds.dart` |
| Remake the icon and splash | `sh tool/icon/render.sh`, then `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create` |

## How a puzzle is made

1. A `PuzzleSpec` says which picture, board size, target difficulty and seed:
   `Campaign` gives one per level; `PuzzleDifficulty` gives one for daily, event and custom puzzles.
2. `BoardBuilder` packs the picture with lines in four passes and keeps it clearable.
3. `PuzzleBuilder` tries several layouts and keeps the valid one closest to the target.
   A "new layout" after failing aims lower, so it is easier.

Everything is seeded, so a level, the daily puzzle or a shared code gives the same board on every phone.

## Release signing

`android/key.properties` and `android/app/upload-keystore.jks` hold the Play Store upload key.
Both are kept out of git. **Back them up somewhere safe:** without them you cannot publish updates.
On a computer without them, release builds fall back to the debug key.

## Before publishing

- **AdMob:** replace Google's test ids in `lib/core/services/ads_service.dart`,
  `android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist` with your own.
- **Play Console:** create the in-app products `hints_5`, `hints_12`, `hints_35`, `starter_pack`
  and the subscription `gaam_pass` (see `lib/features/shop/store_controller.dart`) and set their prices.
- **Festivals:** Holi, Raksha Bandhan, Janmashtami, Navratri and Diwali move every year; add next year's dates in `lib/features/events/festivals.dart`.
- **Privacy:** link a privacy policy in Settings, and add an ad consent form before releasing in Europe or the UK.
- **Purchases** are checked on the phone only. For larger sales, verify them on a server.
