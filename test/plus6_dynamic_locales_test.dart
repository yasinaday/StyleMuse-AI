import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse_ai/localization.dart';
import 'package:stylemuse_ai/locale_completion.dart';
import 'package:stylemuse_ai/closet.dart';

void main() {
  test('dynamic count and token labels translate without losing values', () {
    expect(translate('12 Stil Jetonu ›', 'en'), '12 Style Tokens ›');
    expect(translate('3 ürün seçili', 'en'), '3 products selected');
    expect(translate('Ürün 2', 'en'), 'Item 2');
    expect(translate('6 Stil Jetonu · İyileştir', 'en'),
        '6 Style Tokens · Enhance');
  });
  test('native-only phrases have every non-Turkish locale', () {
    for (final entry in nativePhrases.entries) {
      expect(entry.value.split('|'), hasLength(appLanguages.length - 1),
          reason: entry.key);
      for (final language in appLanguages.skip(1)) {
        final translated = translate(entry.key, language);
        expect(translated, isNotEmpty, reason: '${entry.key} / $language');
        expect(translated, isNot(entry.key),
            reason: '${entry.key} / $language');
      }
    }
  });
}
