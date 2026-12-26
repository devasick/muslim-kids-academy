import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/database/app_database.dart';
import 'core/settings/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerContentLicenses();
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.defaults();
  runApp(ProviderScope(
    overrides: [
      sharedPrefsProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(db),
    ],
    child: const MuslimKidsAcademyApp(),
  ));
}

/// Bundled font licences appear in Parents Area > Open-source licences.
void registerContentLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (pkg, file) in [
      ('Nunito font', 'assets/fonts/Nunito-OFL.txt'),
      ('Noto Naskh Arabic font', 'assets/fonts/NotoNaskhArabic-OFL.txt'),
      ('Amiri Quran font', 'assets/fonts/AmiriQuran-OFL.txt'),
      ('IslamHouse.com and QuranEnc.com content', 'assets/licenses/islamhouse-quranenc.txt'),
      ('Surah names and transliteration (quran-json)', 'assets/licenses/quran-json-CC-BY-SA-4.0.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([pkg], await rootBundle.loadString(file));
    }
  });
}
