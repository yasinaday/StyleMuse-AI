import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/localization.dart';
import 'package:stylemuse_ai/admin_page.dart';
import 'admin_native_test.dart' show FakeAdmin;

void main() {
  testWidgets('admin title and sections use selected language', (tester) async {
    await tester.pumpWidget(LocalStrings(
        language: 'en', child: MaterialApp(home: AdminPage(api: FakeAdmin()))));
    await tester.pumpAndSettle();
    expect(find.text('Admin settings and notifications'), findsOneWidget);
    expect(find.text('Yönetici ayarları ve bildirimler'), findsNothing);
    expect(find.text('Failed and unfinished jobs'), findsOneWidget);
  });
  for (final language in appLanguages.where((x) => x != 'tr')) {
    testWidgets(
        '$language translated shell and pushed profile inherit locale and direction',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = ClosetStore(memory: true);
      await store.updateProfile({}, language: language);
      await tester.pumpWidget(StyleMuseApp(store: store));
      await tester.pumpAndSettle();
      for (final label in ['Giysiler', 'Kombinler', 'Mankenim', 'Profil']) {
        await tester.tap(find.text(translate(label, language)).last);
        await tester.pumpAndSettle();
        if (translate(label, language) != label)
          expect(find.text(label), findsNothing);
        expect(tester.takeException(), isNull, reason: '$language / $label');
      }
      final combined = translate('Stil Profilim ve Bilgilerim', language);
      expect(combined, isNot('Stil Profilim ve Bilgilerim'));
      await tester.tap(find.text(combined));
      await tester.pumpAndSettle();
      expect(find.text(combined), findsOneWidget);
      final field = tester.element(find.byKey(const Key('profile-height')));
      expect(field.dependOnInheritedWidgetOfExactType<LocalStrings>()!.language,
          language);
      expect(Directionality.of(field),
          language == 'ar' ? TextDirection.rtl : TextDirection.ltr);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final backup = find.text(translate('Veri yedekleme', language));
      await tester.scrollUntilVisible(backup, 250);
      await tester.tap(backup);
      await tester.pumpAndSettle();
      expect(find.text(translate('Verilerimi yedekle ↓', language)),
          findsOneWidget);
      expect(Directionality.of(tester.element(find.byType(Scaffold).last)),
          language == 'ar' ? TextDirection.rtl : TextDirection.ltr);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      final tokens = find.text(translate('Stil Jetonu Al', language));
      await tester.ensureVisible(tokens);
      await tester.tap(tokens);
      await tester.pumpAndSettle();
      expect(
          find.text(
              translate('Satın alma henüz kullanıma açık değil.', language)),
          findsOneWidget);
      expect(
          tester
              .widget<FilledButton>(find.byKey(const Key('purchase-login')))
              .onPressed,
          isNotNull);
      expect(tester.takeException(), isNull);
    });
  }
}
