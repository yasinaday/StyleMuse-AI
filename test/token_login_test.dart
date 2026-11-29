import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'package:stylemuse_ai/localization.dart';
import 'ui_api_test.dart' show FixtureTransport, MemorySecure;

class LoginFixtureApi extends StyleMuseApi {
  LoginFixtureApi() : super(storage: MemorySecure());
  bool signedIn = false;
  final paths = <String>[];
  @override
  Future<Map<String, dynamic>?> restoreAccount() async => null;
  @override
  Future<Map<String, dynamic>> account() async => {
        'google_client_id': 'fixture.apps.googleusercontent.com',
        if (signedIn) 'user': {'id': 'fixture'}
      };
  @override
  Future<Map<String, dynamic>> signInGoogle(String token) async {
    signedIn = true;
    return {};
  }

  @override
  Future<Map<String, dynamic>> post(
      String path, Map<String, dynamic> body) async {
    paths.add(path);
    throw const StyleMuseApiException('offline_billing_unavailable');
  }
}

void main() {
  for (final outcome in ['success', 'error']) {
    testWidgets('offline chooser $outcome refreshes billing only after success',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      const channel = MethodChannel('plugins.flutter.io/google_sign_in');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
          (call) async {
        if (call.method == 'signIn') {
          if (outcome == 'error')
            throw PlatformException(
                code: 'sign_in_failed', message: 'ApiException: 10');
          return {
            'id': 'fixture',
            'email': 'fixture@example.test',
            'displayName': 'Fixture'
          };
        }
        if (call.method == 'getTokens')
          return {'idToken': 'offline-fixture-only'};
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
      final api = LoginFixtureApi();
      await tester
          .pumpWidget(StyleMuseApp(store: ClosetStore(memory: true), api: api));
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
      expect(api.signedIn, outcome == 'success');
      expect(api.paths.where((p) => p == '/api/billing/play/config').length,
          outcome == 'success' ? 1 : 0);
      expect(api.paths, isNot(contains('/api/billing/play/verify')));
      expect(
          find.byKey(Key(
              outcome == 'success' ? 'purchase-disabled' : 'purchase-login')),
          findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets(
      'open login action follows all nine current locales without price changes',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = ClosetStore(memory: true);
    await tester.pumpWidget(StyleMuseApp(store: store, api: LoginFixtureApi()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stil Jetonu Al').last);
    await tester.pumpAndSettle();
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
      final action = find.byKey(const Key('purchase-login'));
      expect(
          find.descendant(
              of: action,
              matching: find.text(translate('Google ile giriş yap', language))),
          findsOneWidget);
      expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
      expect(find.byKey(const Key('token-pack-10')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
  testWidgets(
      'unauthenticated token modal offers active Google login and cancellation makes no billing call',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final calls = <String>[];
    const channel = MethodChannel('plugins.flutter.io/google_sign_in');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      calls.add(call.method);
      return null; // Offline native chooser cancellation, not a real login.
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    final transport = FixtureTransport({
      '/api/session': {},
      '/api/account': {'google_client_id': 'fixture.apps.googleusercontent.com'}
    });
    await tester.pumpWidget(StyleMuseApp(
        store: ClosetStore(memory: true),
        api: StyleMuseApi(storage: MemorySecure(), transport: transport)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stil Jetonu Al').last);
    await tester.pumpAndSettle();
    final action = find.byKey(const Key('purchase-login'));
    expect(action, findsOneWidget);
    expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
    expect(
        find.descendant(
            of: action, matching: find.text('Google ile giriş yap')),
        findsOneWidget);
    await tester.ensureVisible(action);
    await tester.pumpAndSettle();
    await tester.tap(action);
    await tester.pumpAndSettle();
    expect(calls, contains('signIn'));
    expect(transport.paths, isNot(contains('/api/billing/play/config')));
    expect(transport.paths, isNot(contains('/api/billing/play/verify')));
    expect(find.byKey(const Key('purchase-login')), findsOneWidget);
  });
}
