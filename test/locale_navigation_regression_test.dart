import 'package:intl/intl.dart' show NumberFormat;
import 'dart:async' show Completer;
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/localization.dart';

const languageNames = {
  'tr': '🇹🇷 Türkçe',
  'en': '🇬🇧 English',
  'de': '🇩🇪 Deutsch',
  'ru': '🇷🇺 Русский',
  'ar': '🇸🇦 العربية',
  'fr': '🇫🇷 Français',
  'hi': '🇮🇳 हिन्दी',
  'zh': '🇨🇳 简体中文',
  'ja': '🇯🇵 日本語'
};
Future<void> selectLanguage(WidgetTester t, String language) async {
  await t
      .tap(find.text(translate('Profil', language == 'tr' ? 'en' : 'tr')).last);
  await t.pumpAndSettle();
  await t.scrollUntilVisible(find.byKey(const Key('app-language')), 160,
      scrollable: find.descendant(
          of: find.byKey(const Key('profile-page')),
          matching: find.byType(Scrollable)));
  await t.tap(find.byKey(const Key('app-language')));
  await t.pumpAndSettle();
  await t.tap(find.text(languageNames[language]!).last);
  await t.pumpAndSettle();
}

void main() {
  for (final language in appLanguages) {
    testWidgets(
        '$language real settings navigation small screen and open modal update',
        (t) async {
      await t.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final store = ClosetStore(memory: true);
      if (language == 'tr') await store.updateProfile({}, language: 'en');
      await t.pumpWidget(StyleMuseApp(store: store));
      await t.pumpAndSettle();
      await selectLanguage(t, language);
      expect(store.language, language);
      for (final label in [
        'Keşfet',
        'Giysiler',
        'Kombinler',
        'Mankenim',
        'Profil'
      ]) {
        await t.tap(find.text(translate(label, language)).last);
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: '$language $label overflow');
        expect(Directionality.of(t.element(find.byType(Scaffold).first)),
            language == 'ar' ? TextDirection.rtl : TextDirection.ltr);
      }
      final editor =
          find.text(translate('Stil Profilim ve Bilgilerim', language));
      await t.ensureVisible(editor);
      await t.tap(editor);
      await t.pumpAndSettle();
      expect(find.text(translate('Boy (cm)', language)), findsOneWidget);
      final next = language == 'en' ? 'de' : 'en';
      await store.updateProfile({}, language: next);
      await t.pumpAndSettle();
      expect(find.text(translate('Boy (cm)', next)), findsOneWidget,
          reason: 'pushed page cannot retain captured locale');
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      final tokens = find.text(translate('Stil Jetonu Al', next));
      await t.ensureVisible(tokens);
      await t.tap(tokens);
      await t.pumpAndSettle();
      expect(find.text(translate('Stil Jetonu Al', next)), findsWidgets);
      await store.updateProfile({}, language: language);
      await t.pumpAndSettle();
      expect(
          find.text(
              translate('Satın alma henüz kullanıma açık değil.', language)),
          findsOneWidget);
      expect(
          find.text(
              'USD ${NumberFormat.decimalPatternDigits(locale: language, decimalDigits: 2).format(3)}'),
          findsOneWidget);
      expect(
          t
              .widget<FilledButton>(find.byKey(const Key('purchase-login')))
              .onPressed,
          isNotNull);
      expect(find.text(translate('Ayırma · Fotoğraf başına 1 jeton', language)),
          findsNothing);
      expect(t.takeException(), isNull,
          reason: '$language token modal overflow');
    });
  }
  for (final language in appLanguages) {
    testWidgets(
        '$language late gallery failure uses current locale and shown notification follows changes',
        (t) async {
      final store = ClosetStore(memory: true);
      final pending = Completer<Uint8List?>();
      if (language == 'tr') await store.updateProfile({}, language: 'en');
      await t.pumpWidget(
          StyleMuseApp(store: store, pickPhoto: (_) => pending.future));
      await t.pumpAndSettle();
      await selectLanguage(t, language);
      await t.tap(find.text(translate('Giysiler', language)).last);
      await t.pumpAndSettle();
      final add = find.byKey(const Key('manual-add'));
      await t.ensureVisible(add);
      await t.tap(add);
      await t.pumpAndSettle();
      await t.tap(find.text(translate('Galeri', language)));
      await t.pumpAndSettle();
      final other = language == 'en' ? 'de' : 'en';
      await store.updateProfile({}, language: other);
      await t.pumpAndSettle();
      await store.updateProfile({}, language: language);
      await t.pumpAndSettle();
      pending.completeError(Exception('injected gallery failure'));
      await t.pumpAndSettle();
      const message =
          'Kıyafet kaydedilemedi. Telefonun depolama alanını kontrol et.';
      expect(find.text(translate(message, language)), findsOneWidget);
      await store.updateProfile({}, language: other);
      await t.pump();
      expect(find.text(translate(message, other)), findsOneWidget);
    });
  }
}
