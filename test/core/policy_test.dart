import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the "free, offline, no tracking" promises at the source level.
void main() {
  test('release Android manifest requests no internet, location, camera or mic', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    for (final p in ['INTERNET', 'LOCATION', 'CAMERA', 'RECORD_AUDIO', 'AD_ID']) {
      expect(manifest.contains(p), isFalse, reason: p);
    }
  });

  test('no ads, billing, analytics, tracking or runtime font-fetching packages', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final banned in [
      'google_mobile_ads', 'in_app_purchase', 'purchases_flutter', 'firebase_analytics',
      'firebase_crashlytics', 'sentry', 'amplitude', 'mixpanel', 'facebook', 'google_fonts',
      'appsflyer', 'adjust_sdk', 'geolocator', 'camera',
    ]) {
      expect(pubspec.contains(banned), isFalse, reason: banned);
    }
  });

  test('every English UI string has an Arabic translation', () {
    Set<String> read(String f) => (jsonDecode(File(f).readAsStringSync()) as Map<String, dynamic>)
        .keys
        .where((k) => !k.startsWith('@'))
        .toSet();
    expect(read('lib/l10n/app_ar.arb'), read('lib/l10n/app_en.arb'));
  });
}
