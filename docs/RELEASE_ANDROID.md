# Android release guide (Google Play)

## 0. One-time decisions
- **Application ID** (`android/app/build.gradle.kts`): currently `org.muslimkidsacademy.app`. It can never change after the first upload, so confirm it first (for example, match the prefix of your other apps).
- **Release track**: start with **Closed testing**, then go to Production once reviewed modules are ready.

## 1. Create the upload key (once, on your computer)
```bash
keytool -genkey -v -keystore ~/muslim-kids-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Keep the `.jks` file and its passwords safe (password manager plus a backup). Google Play App Signing holds the real app-signing key; this is only the upload key.

Create `android/key.properties` (it's in `.gitignore`, so never commit it):
```
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=/absolute/path/to/muslim-kids-upload.jks
```

## 2. Build
```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze && flutter test
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`.

**Internal testing only:** add `--dart-define=SHOW_DRAFTS=true` so testers can see content that is still awaiting review (shown with a DRAFT ribbon). Without it, release builds hide every unreviewed item, which today is everything except Duas and Quran. Never upload a `SHOW_DRAFTS` build to closed testing or production. Bump `version:` in `pubspec.yaml` (e.g. `1.0.1+2`) for every upload; the number after `+` must always increase.

**Or in GitHub Actions**: `.github/workflows/android.yml` builds and tests on every push. Add the repository secrets `KEYSTORE_BASE64` (`base64 -w0 muslim-kids-upload.jks`), `KEYSTORE_PASSWORD`, `KEY_ALIAS` and `KEY_PASSWORD` to get a signed `.aab` as a downloadable artifact.

## 3. Play Console
1. **Create app** → name "Muslim Kids Academy", default language English, App, Free.
2. **App content** (answers in `docs/PLAY_STORE_LISTING.md`): privacy policy URL, ads = No, app access = all functionality available without login, content rating, target audience (5 and under, 6–8, 9–12), data safety, government app = No, financial features = None, health = No.
3. **Store listing**: paste the texts from `docs/PLAY_STORE_LISTING.md` and upload the icon (512×512), feature graphic (1024×500) and at least 2 phone screenshots (plus 7" and 10" tablet screenshots, recommended for kids apps).
4. **Testing → Closed testing** → create a track, add testers (an email list), upload the `.aab`, then roll out.
5. When modules are reviewed and complete: **Production** → promote the release.

## 4. Before every release
- [ ] `flutter analyze` and `flutter test` are clean.
- [ ] All shown religious content is `approved` (drafts are hidden automatically in release builds; check that what remains is enough to be useful).
- [ ] `test/screenshots/public_version_test.dart` pictures looked at; the store listing and screenshots match them. (The owner chose on 2026-12-26 to go public with Duas and Quran only; other sections say "Coming soon".)
- [ ] Tested on a real low-end Android phone and a tablet.
- [ ] Privacy policy still matches the app's behaviour.
