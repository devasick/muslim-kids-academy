# Muslim Kids Academy

*Learn, Play & Grow with Islam.*

A free-forever, ad-free, offline Islamic learning app for children aged 4–12, built with Flutter for Android and iOS. A charitable project (Sadaqah Jariyah): no ads, no purchases, no accounts, no tracking.

## Status

Phase 1 (Foundation) is complete. See [docs/STATUS.md](docs/STATUS.md) for what's done and what's next, and [docs/PLAN.md](docs/PLAN.md) for the architecture and phased plan.

## Requirements

- Flutter 3.50+ (stable), Dart 3.14+
- Android: Android Studio / Android SDK 35+, JDK 17
- iOS: macOS with Xcode 16+ and CocoaPods

## Getting started

```bash
flutter pub get
dart run build_runner build      # Drift database code
flutter gen-l10n                 # usually automatic on build
flutter run
```

## Quality checks

```bash
flutter analyze
flutter test                                   # unit, widget, RTL, layout, accessibility, policy tests
flutter test test/screenshots --tags screenshots --run-skipped --update-goldens   # regenerate docs/screenshots
```

## Building for release

**Android**
1. Create an upload keystore and `android/key.properties` (never commit either).
2. Configure `signingConfigs` in `android/app/build.gradle.kts`.
3. `flutter build appbundle --release`

The release manifest declares no internet permission; the app is fully offline.

**iOS**
1. Open `ios/Runner.xcworkspace` in Xcode, set the team and bundle id `org.muslimkidsacademy.muslimKidsAcademy` (change if needed).
2. `flutter build ipa --release`
3. Submit under the Kids category; there are no third-party SDKs to declare.

## Project layout

```
lib/
  core/           database (Drift), settings, router, module catalog
  design_system/  tokens, theme, code-drawn illustrations, shared widgets
  features/       splash, onboarding, home, shell, hubs, parents
  l10n/           ARB files (en, ar) → generated localizations
assets/fonts/     Nunito and Noto Naskh Arabic (SIL OFL)
docs/             plan, status, privacy policy, attribution, review checklist, screenshots
test/             unit, widget and screenshot tests
```

## Adding a language

Add `lib/l10n/app_<code>.arb` with every key from `app_en.arb`, add the option to `LanguagePicker`, and run the tests (the policy test checks key parity for Arabic; extend it for new languages).

## Religious content policy

No Quran text, hadith, dua or ruling is written from memory. Every religious item carries source references and a review status; anything not approved is excluded from release builds. Duas and Quran were approved by the app owner on 2026-12-26, not by a scholar. See [docs/RELIGIOUS_REVIEW_CHECKLIST.md](docs/RELIGIOUS_REVIEW_CHECKLIST.md).
# muslim-kids-academy
