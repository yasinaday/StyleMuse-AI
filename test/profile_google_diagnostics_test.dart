import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'package:stylemuse_ai/localization.dart';
import 'google_diagnostics_test.dart' show Memory, FlowTransport, Transport;

void main() {
  for (final entry in {
    'unknown_native': ('native_token', 'google_sign_in_failed'),
    'api_rejected': ('api_verification', 'google_identity_invalid'),
    'future_api_error': ('api_verification', 'unknown_error'),
    'config_error': ('configuration', 'google_not_configured'),
    'profile_missing': ('profile_load', 'profile_unavailable'),
    'profile_error': ('profile_load', 'unknown_error'),
    'profile_401': ('profile_load', 'unauthorized'),
  }.entries) {
    testWidgets('actual signed-out PROFILE login button diagnoses ${entry.key}',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 680));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const channel = MethodChannel('plugins.flutter.io/google_sign_in');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
          (call) async {
        if (call.method == 'signIn') {
          if (entry.key == 'unknown_native') {
            throw PlatformException(
                code: 'future_secret_code_PRIVATE',
                message: 'private@example.test SECRET_TOKEN');
          }
          return {'id': 'fixture', 'email': 'private@example.test'};
        }
        if (call.method == 'getTokens') return {'idToken': 'SECRET_TOKEN'};
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
      final normal = FlowTransport(entry.key);
      final unauthorized = Transport();
      final store = ClosetStore(memory: true);
      await tester.pumpWidget(StyleMuseApp(
          store: store,
          api: StyleMuseApi(
              storage: Memory(),
              transport: entry.key == 'profile_401' ? unauthorized : normal)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil').last);
      await tester.pumpAndSettle();
      // This is the profile row itself, not the purchase modal or a state call.
      final action = find.widgetWithText(TextButton, 'Google ile giriş yap');
      expect(action, findsOneWidget);
      await tester.ensureVisible(action);
      await tester.pumpAndSettle();
      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('google-login-diagnostic')), findsOneWidget);
      final diagnostic =
          tester.widget<SelectableText>(find.byType(SelectableText)).data!;
      expect(
          diagnostic,
          matches(RegExp(
              '^${entry.value.$1} / ${entry.value.$2}\\n[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\$')));
      for (final secret in [
        'PRIVATE',
        'private@example.test',
        'SECRET_TOKEN'
      ]) {
        expect(find.textContaining(secret), findsNothing);
        expect(diagnostic, isNot(contains(secret)));
      }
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
        final message = entry.value.$1 == 'profile_load'
            ? 'Google girişi doğrulandı, profil yüklenemedi. Girişi tekrarlamadan önce profili yenile.'
            : 'Google bağlantısı tamamlanamadı. Lütfen tekrar dene.';
        expect(find.text(translate(message, language)), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      final paths =
          entry.key == 'profile_401' ? unauthorized.paths : normal.paths;
      final ids = entry.key == 'profile_401' ? unauthorized.ids : normal.ids;
      expect(
          paths.every((p) => [
                '/api/session',
                '/api/account',
                '/api/auth/google/android'
              ].contains(p)),
          isTrue);
      expect(paths.where((p) => p == '/api/session').length, 1);
      expect(ids.toSet().length, 1);
      expect(diagnostic, contains(ids.first!));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
