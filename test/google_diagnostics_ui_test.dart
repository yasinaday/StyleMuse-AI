import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/localization.dart';
import 'token_login_test.dart' show LoginFixtureApi;

void main() {
  testWidgets('release-visible login diagnosis is safe and persistent',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    const channel = MethodChannel('plugins.flutter.io/google_sign_in');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      if (call.method == 'signIn')
        throw PlatformException(
            code: 'future_secret_code_PRIVATE',
            message: 'private@example.test SECRET_TOKEN');
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    final store = ClosetStore(memory: true);
    await tester.pumpWidget(StyleMuseApp(store: store, api: LoginFixtureApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stil Jetonu Al').last);
    await tester.pumpAndSettle();
    final action = find.byKey(const Key('purchase-login'));
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('google-login-diagnostic')), findsOneWidget);
    expect(find.textContaining('native_token / google_sign_in_failed'),
        findsOneWidget);
    expect(find.textContaining('PRIVATE'), findsNothing);
    expect(find.textContaining('private@example.test'), findsNothing);
    expect(find.textContaining('SECRET_TOKEN'), findsNothing);
    for (final language in [
      'tr',
      'en',
      'de',
      'ru',
      'ar',
      'fr',
      'hi',
      'zh',
      'ja'
    ]) {
      await store.updateProfile({}, language: language);
      await tester.pumpAndSettle();
      expect(
          find.text(translate(
              'Google bağlantısı tamamlanamadı. Lütfen tekrar dene.',
              language)),
          findsOneWidget);
      expect(find.textContaining('native_token / google_sign_in_failed'),
          findsOneWidget);
      expect(
          translate(
              'Google girişi doğrulandı, profil yüklenemedi. Girişi tekrarlamadan önce profili yenile.',
              language),
          isNotEmpty);
    }
    expect(tester.takeException(), isNull);
  });
}
