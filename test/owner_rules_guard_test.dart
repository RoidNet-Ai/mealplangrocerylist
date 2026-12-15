import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealplangrocerylist/core/config/app_config.dart';

/// Owner rules guard (Muhammad, 2026-12-15). Fails CI when:
/// - the Turkish number appears anywhere in lib/ (or store descriptions),
/// - any phone number is rendered as text in the UI,
/// - the WhatsApp contact/message is not the Syrian number with the exact
///   development-inquiry wording,
/// - Arabic-Indic digits appear in lib/,
/// - the native ad goes back to the plugin template / ImageView main asset
///   instead of our own MediaView factories.
void main() {
  String readAll(String dir, List<String> exts) {
    final buf = StringBuffer();
    for (final e in Directory(dir).listSync(recursive: true)) {
      if (e is File && exts.any(e.path.endsWith)) {
        buf.writeln(e.readAsStringSync());
      }
    }
    return buf.toString();
  }

  final lib = readAll('lib', ['.dart']);

  test('no Turkish number anywhere user-visible', () {
    expect(lib.contains('+90'), isFalse, reason: 'Turkish number in lib/');
    expect(lib.contains('905510185488'), isFalse);
    for (final p in [
      'fastlane/metadata/android/ar/full_description.txt',
      'fastlane/metadata/android/en-US/full_description.txt',
      'fastlane/metadata/ios/ar-SA/description.txt',
      'fastlane/metadata/ios/en-US/description.txt',
      '.github/play_listings.py',
    ]) {
      final text = File(p).readAsStringSync();
      expect(text.contains('905510185488'), isFalse, reason: p);
      expect(text.contains('+90'), isFalse, reason: p);
    }
  });

  test('no phone number rendered as text', () {
    // The Syrian number may exist only inside AppConfig's wa.me link.
    final settings = File(
      'lib/features/settings/settings_page.dart',
    ).readAsStringSync();
    expect(settings.contains('whatsappNumber'), isFalse);
    expect(settings.contains('supportPhone'), isFalse);
    expect(RegExp(r"Text\([^)]*Phone").hasMatch(lib), isFalse);
    expect(RegExp(r"subtitle:.*Text\(AppConfig\.").hasMatch(lib), isFalse);
    // Exactly one WhatsApp entry point in the UI.
    expect('getWhatsappUrl'.allMatches(lib).length, 2,
        reason: 'definition + one settings button');
    expect(lib.contains('whatsappChannelUrl'), isFalse);
  });

  test('WhatsApp is the Syrian number with the exact message', () {
    expect(AppConfig.whatsappNumber, '+963933025098');
    final ar = Uri.parse(AppConfig.getWhatsappUrl(ar: true));
    expect(ar.host, 'wa.me');
    expect(ar.path, '/963933025098');
    expect(
      ar.queryParameters['text'],
      'السلام عليكم، أنا قادم من تطبيق ${AppConfig.appNameAr} '
      'وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.',
    );
    final en = Uri.parse(AppConfig.getWhatsappUrl(ar: false));
    expect(
      en.queryParameters['text'],
      'Hello, I am coming from ${AppConfig.appNameEn} app and I want to '
      'inquire about custom app development services.',
    );
  });

  test('Latin digits only: no Arabic-Indic digits in lib/', () {
    expect(
      RegExp(r'[\u0660-\u0669\u06F0-\u06F9]').hasMatch(lib),
      isFalse,
      reason: 'Arabic-Indic digit found in lib/',
    );
  });

  test('native ad uses own MediaView factories, not the plugin template', () {
    expect(lib.contains('nativeTemplateStyle'), isFalse);
    expect(lib.contains('factoryId'), isTrue);
    final kt = File(
      'android/app/src/main/kotlin/com/roidnet/mealplangrocerylist/'
      'MealPlanNativeAdFactory.kt',
    ).readAsStringSync();
    expect(kt.contains('com.google.android.gms.ads.nativead.MediaView'), isTrue);
    expect(kt.contains('setMediaView'), isTrue);
    expect(kt.contains('mediaContent'), isTrue);
    final layout = File(
      'android/app/src/main/res/layout/native_ad_layout.xml',
    ).readAsStringSync();
    expect(
      layout.contains('com.google.android.gms.ads.nativead.MediaView'),
      isTrue,
    );
    final swift = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    expect(swift.contains('MediaView'), isTrue);
    expect(swift.contains('NativeAdView'), isTrue);
    expect(swift.contains('registerNativeAdFactory'), isTrue);
  });

  test('ads policy guards stay in place', () {
    final full = File('lib/core/ads/full_screen_ads.dart').readAsStringSync();
    expect(full.contains('interstitialInterval'), isTrue);
    expect(full.contains('appOpenInterval'), isTrue);
    expect(full.contains('paywallOpenCount'), isTrue);
    expect(full.contains('onboardingOpenCount'), isTrue);
    expect(full.contains('ProStore.instance.pro'), isTrue);
    final banner = File('lib/core/ads/banner_ad_bar.dart').readAsStringSync();
    expect(banner.contains('SizedBox.shrink'), isTrue,
        reason: 'no-fill banner must collapse, no empty frame');
  });
}
