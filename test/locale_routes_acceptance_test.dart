import 'dart:async';
import 'dart:typed_data';
import 'dart:convert';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/admin_page.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/localization.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'ui_api_test.dart' show MemorySecure, FixtureTransport;
import 'locale_navigation_regression_test.dart' show selectLanguage;

class LocaleAdminTransport extends FixtureTransport {
  LocaleAdminTransport()
      : super({
          '/api/account': {
            'user': {
              'provider': 'google',
              'id': 'locale-fixture',
              'name': 'Ada',
              'admin': true
            },
            'balance': 516
          },
          '/api/admin/overview': {
            'jobs': [],
            'settings': {'inference_enabled': false}
          },
          '/api/admin/replicate-credit/status': {'available_usd': '5.67'},
          '/api/billing/play/config': {},
        });
  final pending = Completer<ApiResponse>();
  @override
  Future<ApiResponse> post(
      Uri url, Map<String, String> headers, Map<String, dynamic> body) {
    if (url.path == '/api/admin/fal-credit/status') {
      paths.add(url.path);
      return pending.future;
    }
    return super.post(url, headers, body);
  }
}

void main() {
  for (final language in appLanguages) {
    testWidgets(
        '$language actual admin, avatar picker, crop, closet confirmation, delayed read',
        (t) async {
      await t.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => t.binding.setSurfaceSize(null));
      final store = ClosetStore(memory: true);
      if (language == 'tr') await store.updateProfile({}, language: 'en');
      final bytes =
          Uint8List.fromList(img.encodePng(img.Image(width: 80, height: 120)));
      await store.addGarment(
          image: 'data:image/png;base64,${base64Encode(bytes)}',
          category: 'Elbise');
      final secure = MemorySecure(), transport = LocaleAdminTransport();
      final api = StyleMuseApi(storage: secure, transport: transport);
      secure.values['stylemuse.session.${api.baseUrl.host}'] =
          '__Host-stylemuse_session=locale-fixture';
      await t.pumpWidget(StyleMuseApp(
          store: store, api: api, pickPhoto: (_) => Future.value(bytes)));
      await t.pumpAndSettle();
      await selectLanguage(t, language);
      final profile =
          find.text(translate('Stil Profilim ve Bilgilerim', language));
      await t.ensureVisible(profile);
      await t.tap(profile);
      await t.pumpAndSettle();
      expect(find.byKey(const Key('profile-avatar')), findsOneWidget);
      await t.tap(find.byKey(const Key('profile-avatar-pencil')));
      await t.pumpAndSettle();
      expect(find.text(translate('Galeri', language)), findsOneWidget);
      await t.tap(find.text(translate('Galeri', language)));
      await t.pumpAndSettle();
      expect(
          find.text(translate('Fotoğrafı düzenle', language)), findsOneWidget);
      final other = language == 'en' ? 'ar' : 'en';
      await store.updateProfile({}, language: other);
      await t.pumpAndSettle();
      expect(find.text(translate('Fotoğrafı düzenle', other)), findsOneWidget);
      await store.updateProfile({}, language: language);
      await t.pumpAndSettle();
      await t.tap(find.text(translate('Vazgeç', language)));
      await t.pumpAndSettle();
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      final admin =
          find.text(translate('Yönetici ayarları ve bildirimler', language));
      await t.ensureVisible(admin);
      await t.tap(admin);
      await t.pumpAndSettle();
      expect(find.text(translate('Başarısız ve yarım kalan işler', language)),
          findsOneWidget);
      final section = find.text(translate('Sağlayıcı bakiye takibi', language));
      await t.scrollUntilVisible(section, 160);
      await t.ensureVisible(section);
      await t.pumpAndSettle();
      await t.tap(section);
      await t.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('provider-loading')), findsOneWidget);
      final beforeList =
          t.widget<ListView>(find.byType(ListView).last).controller!;
      await store.updateProfile({}, language: other);
      await t.pump();
      expect(t.widget<ListView>(find.byType(ListView).last).controller,
          same(beforeList));
      transport.pending
          .complete(ApiResponse(502, {'error': 'provider_unavailable'}));
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
          find.text(translate('Sağlayıcı bakiye takibi', other)), 160,
          scrollable: find
              .descendant(
                  of: find.byType(AdminPage), matching: find.byType(Scrollable))
              .first);
      await t.ensureVisible(
          find.text(translate('Sağlayıcı bakiye takibi', other)));
      await t.pumpAndSettle();
      expect(
          find.text(
              'fal.ai · ${translate('Bakiye alınamadı', other)}: provider_unavailable'),
          findsOneWidget);
      await store.updateProfile({}, language: language);
      await t.pumpAndSettle();
      expect(
          find.text(
              'fal.ai · ${translate('Bakiye alınamadı', language)}: provider_unavailable'),
          findsOneWidget);
      expect(Directionality.of(t.element(find.byType(Scaffold).last)),
          language == 'ar' ? TextDirection.rtl : TextDirection.ltr);
      expect(t.takeException(), isNull,
          reason: '$language admin/crop/profile overflow');
      await t.tap(find.byType(BackButton));
      await t.pumpAndSettle();
      await t.tap(find.text(translate('Giysiler', language)).last);
      await t.pumpAndSettle();
      final menu = find.byKey(const Key('garment-menu-0'));
      await t.scrollUntilVisible(menu, 180,
          scrollable: find
              .descendant(
                  of: find.byKey(const Key('wardrobe-page')),
                  matching: find.byType(Scrollable))
              .first);
      await t.ensureVisible(menu);
      await t.pumpAndSettle();
      await t.tap(menu);
      await t.pumpAndSettle();
      await t.tap(find.text(translate('Sil', language)));
      await t.pumpAndSettle();
      expect(find.text(translate('Kıyafet silinsin mi?', language)),
          findsOneWidget);
      await store.updateProfile({}, language: other);
      await t.pumpAndSettle();
      expect(
          find.text(translate('Kıyafet silinsin mi?', other)), findsOneWidget);
      await t.tap(find.text(translate('Vazgeç', other)));
      await t.pumpAndSettle();
      expect(store.items, hasLength(1));
      expect(
          transport.paths.every((p) =>
              p == '/api/account' ||
              p.startsWith('/api/admin/') ||
              p == '/api/billing/play/config'),
          isTrue);
      expect(
          transport.paths.where((p) =>
              p.contains('/predict') ||
              p.contains('/extract') ||
              p.contains('/verify')),
          isEmpty);
      expect(t.takeException(), isNull,
          reason: '$language closet confirmation overflow');
    });
  }
}
