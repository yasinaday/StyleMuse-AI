import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show NumberFormat;
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/localization.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'ui_api_test.dart' show MemorySecure, FixtureTransport;
import 'locale_navigation_regression_test.dart' show selectLanguage;

void main() {
  for (final language in appLanguages) {
    testWidgets(
        '$language fresh discovery model selector validation and backup confirmation use live locale',
        (t) async {
      await t.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final store = ClosetStore(memory: true);
      if (language == 'tr') await store.updateProfile({}, language: 'en');
      final transport = FixtureTransport({});
      final api = StyleMuseApi(storage: MemorySecure(), transport: transport);
      await t.pumpWidget(StyleMuseApp(store: store, api: api));
      await t.pumpAndSettle();
      await selectLanguage(t, language);
      await t.tap(find.text(translate('Keşfet', language)).last);
      await t.pumpAndSettle();
      expect(find.byKey(const Key('token-packs')), findsOneWidget);
      expect(find.text(translate('Stilini Keşfet', language)), findsWidgets);
      await t.tap(find.text(translate('Mankenim', language)).last);
      await t.pumpAndSettle();
      final model = find.byKey(const Key('select-mannequin'));
      await Scrollable.ensureVisible(t.element(model), alignment: 0.3);
      await t.pumpAndSettle();
      await t.tap(model);
      await t.pumpAndSettle();
      expect(find.text(translate('Profil mankeni', language)), findsOneWidget);
      if (language != 'tr') {
        expect(translate('Profil mankeni', language), isNot('Profil mankeni'));
        expect(find.text('Manken 1'), findsNothing);
      }
      final other = language == 'en' ? 'ar' : 'en';
      await store.updateProfile({}, language: other);
      await t.pumpAndSettle();
      expect(find.text(translate('Profil mankeni', other)), findsOneWidget);
      await t.tap(find.byKey(const Key('mannequin-model-1')));
      await t.pumpAndSettle();
      expect(store.profile['studioMannequin'], '1');
      await store.updateProfile({}, language: language);
      await t.pumpAndSettle();
      await t.tap(find.text(translate('Profil', language)).last);
      await t.pumpAndSettle();
      final profile =
          find.text(translate('Stil Profilim ve Bilgilerim', language));
      await t.ensureVisible(profile);
      await t.tap(profile);
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('profile-height')), '2');
      await t.tap(find.byKey(const Key('save-profile')));
      await t.pumpAndSettle();
      String range(String l) =>
          '${NumberFormat.decimalPattern(l).format(80)}–${NumberFormat.decimalPattern(l).format(250)}';
      expect(find.text(range(language)), findsOneWidget);
      await store.updateProfile({}, language: other);
      await t.pumpAndSettle();
      expect(find.text(range(other)), findsOneWidget);
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await store.updateProfile({}, language: language);
      await t.pumpAndSettle();
      final backup = find.text(translate('Veri yedekleme', language));
      await t.scrollUntilVisible(backup, 160);
      await t.ensureVisible(backup);
      await t.tap(backup);
      await t.pumpAndSettle();
      final reset = find.text(translate('Dolabı sıfırla', language));
      await t.ensureVisible(reset);
      await t.pumpAndSettle();
      await t.tap(reset);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      const warning =
          'Dolaptaki tüm kıyafetler ve kayıtlı kombinler silinecek. Emin misin?';
      expect(find.text(translate(warning, language)), findsOneWidget);
      await store.updateProfile({}, language: other);
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text(translate(warning, other)), findsOneWidget);
      await t.tap(find.text(translate('Vazgeç', other)));
      await t.pumpAndSettle();
      expect(transport.paths, isEmpty,
          reason: 'fresh app uses no real account/payment/inference request');
      expect(t.takeException(), isNull,
          reason: '$language extra reachable routes overflow');
    });
  }
}
