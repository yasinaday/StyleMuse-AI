import 'dart:convert';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/localization.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'locale_navigation_regression_test.dart' show selectLanguage;
import 'ui_api_test.dart' show MemorySecure, FixtureTransport;

void main() {
  for (final language in appLanguages) {
    testWidgets(
        '$language formats account tokens and saved date without changing stored values',
        (t) async {
      final store = ClosetStore(memory: true);
      if (language == 'tr') await store.updateProfile({}, language: 'en');
      final data =
          'data:image/png;base64,${base64Encode(img.encodePng(img.Image(width: 30, height: 40)))}';
      store.looks = [
        {'aiImage': data, 'date': '2026-11-28T10:00:00Z', 'occasion': 'Günlük'}
      ];
      final secure = MemorySecure(),
          transport = FixtureTransport({
            '/api/account': {
              'balance': 1234,
              'user': {'id': 'locale', 'provider': 'google'}
            }
          });
      final api = StyleMuseApi(storage: secure, transport: transport);
      secure.values['stylemuse.session.${api.baseUrl.host}'] =
          '__Host-stylemuse_session=fixture';
      await t.pumpWidget(StyleMuseApp(store: store, api: api));
      await t.pumpAndSettle();
      await selectLanguage(t, language);
      final count = NumberFormat.decimalPattern(language).format(1234);
      expect(
          find.text(
              translate('{n} Stil Jetonu', language).replaceAll('{n}', count) +
                  ' ›'),
          findsOneWidget);
      await t.tap(find.text(translate('Kombinler', language)).last);
      await t.pumpAndSettle();
      final date = DateFormat.yMd(language).format(DateTime.utc(2026, 11, 28));
      await t.scrollUntilVisible(find.byKey(const Key('saved-look-0')), 180,
          scrollable: find
              .descendant(
                  of: find.byKey(const Key('outfits-page')),
                  matching: find.byType(Scrollable))
              .first);
      expect(find.text(date), findsOneWidget);
      expect(store.looks.single['date'], '2026-11-28T10:00:00Z');
      expect(t.takeException(), isNull);
    });
  }
}
