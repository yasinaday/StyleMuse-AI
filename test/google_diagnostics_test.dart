import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse_ai/native_services.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';

class Memory implements SecureStore {
  final data = <String, String>{};
  @override
  Future<String?> read(String key) async => data[key];
  @override
  Future<void> write(String key, String value) async {
    data[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    data.remove(key);
  }
}

class Transport implements ApiTransport {
  final paths = <String>[];
  final ids = <String?>[];
  @override
  Future<ApiResponse> post(
      Uri url, Map<String, String> headers, Map<String, dynamic> body) async {
    paths.add(url.path);
    ids.add(headers['X-Request-ID']);
    if (url.path == '/api/session')
      return const ApiResponse(200, {},
          sessionCookie: '__Host-stylemuse_session=fixture');
    if (url.path == '/api/auth/google/android')
      return const ApiResponse(200, {
        'user': {'id': 'fixture'}
      });
    if (paths.contains('/api/auth/google/android'))
      return const ApiResponse(401, {'error': 'unauthorized'});
    return const ApiResponse(
        200, {'google_client_id': 'fixture.apps.googleusercontent.com'});
  }
}

class FlowTransport implements ApiTransport {
  FlowTransport(this.mode);
  final String mode;
  final paths = <String>[];
  final ids = <String?>[];
  @override
  Future<ApiResponse> post(
      Uri url, Map<String, String> headers, Map<String, dynamic> body) async {
    paths.add(url.path);
    ids.add(headers['X-Request-ID']);
    if (url.path == '/api/session')
      return const ApiResponse(200, {},
          sessionCookie: '__Host-stylemuse_session=fixture');
    if (url.path == '/api/auth/google/android') {
      if (mode == 'api_rejected')
        return const ApiResponse(401, {'error': 'google_identity_invalid'});
      if (mode == 'future_api_error')
        return const ApiResponse(
            500, {'error': 'SECRET_TOKEN private@example.test'});
      return const ApiResponse(200, {
        'user': {'id': 'fixture'}
      });
    }
    if (mode == 'config_error')
      return const ApiResponse(503, {'error': 'google_not_configured'});
    if (paths.contains('/api/auth/google/android')) {
      if (mode == 'profile_missing')
        return const ApiResponse(200, {'user': null});
      if (mode == 'profile_error')
        return const ApiResponse(500, {'error': 'PRIVATE_ACCOUNT_KEY'});
      return const ApiResponse(200, {
        'user': {'id': 'fixture'}
      });
    }
    return const ApiResponse(
        200, {'google_client_id': 'fixture.apps.googleusercontent.com'});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final mode in [
    'success',
    'cancel',
    'cancel_exception',
    'missing_token',
    'network',
    'developer',
    'unknown_native',
    'api_rejected',
    'future_api_error',
    'config_error',
    'profile_missing',
    'profile_error'
  ]) {
    test('injected complete flow $mode is private and stage-specific',
        () async {
      const channel = MethodChannel('plugins.flutter.io/google_sign_in');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'signIn') {
          if (mode == 'cancel') return null;
          if (mode == 'cancel_exception')
            throw PlatformException(
                code: 'sign_in_canceled', message: 'SECRET_TOKEN');
          if (mode == 'developer')
            throw PlatformException(
                code: 'sign_in_failed',
                message: 'ApiException: 10: private@example.test');
          if (mode == 'network')
            throw PlatformException(
                code: 'network_error', message: 'SECRET_TOKEN');
          if (mode == 'unknown_native')
            throw PlatformException(
                code: 'future_native_code',
                message:
                    'SECRET_TOKEN private@example.test PRIVATE_ACCOUNT_KEY');
          return {'id': 'fixture', 'email': 'private@example.test'};
        }
        if (call.method == 'getTokens')
          return mode == 'missing_token'
              ? <String, dynamic>{}
              : {'idToken': 'SECRET_TOKEN'};
        return null;
      });
      addTearDown(() => TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
      final logs = <String>[];
      final previousPrint = debugPrint;
      debugPrint = (String? message, {int? wrapWidth}) {
        logs.add(message ?? '');
      };
      addTearDown(() => debugPrint = previousPrint);
      final transport = FlowTransport(mode);
      Object? failure;
      Map<String, dynamic>? result;
      await runZoned(() async {
        try {
          result = await googleAccountSignIn(
              StyleMuseApi(storage: Memory(), transport: transport));
        } catch (e) {
          failure = e;
        }
      }, zoneSpecification:
          ZoneSpecification(print: (self, parent, zone, line) {
        logs.add(line);
      }));
      for (final secret in [
        'SECRET_TOKEN',
        'private@example.test',
        'PRIVATE_ACCOUNT_KEY'
      ]) {
        expect(logs.join(), isNot(contains(secret)));
      }
      if (mode == 'success') {
        expect(result?['user'], isA<Map>());
        expect(failure, isNull);
      } else if (mode.startsWith('cancel')) {
        expect(result, isNull);
        expect(failure, isNull);
        expect(transport.paths, isNot(contains('/api/auth/google/android')));
      } else {
        expect(failure, isA<GoogleLoginFailure>());
        final e = failure as GoogleLoginFailure;
        final expectedStage = mode == 'config_error'
            ? 'configuration'
            : mode.startsWith('profile_')
                ? 'profile_load'
                : ['api_rejected', 'future_api_error'].contains(mode)
                    ? 'api_verification'
                    : 'native_token';
        expect(e.stage, expectedStage);
        final expectedCode = {
          'missing_token': 'google_id_token_unavailable',
          'network': 'google_network_error',
          'developer': 'google_oauth_configuration_error',
          'unknown_native': 'google_sign_in_failed',
          'api_rejected': 'google_identity_invalid',
          'future_api_error': 'unknown_error',
          'config_error': 'google_not_configured',
          'profile_missing': 'profile_unavailable',
          'profile_error': 'unknown_error'
        }[mode];
        expect(e.code, expectedCode);
        for (final secret in [
          'SECRET_TOKEN',
          'private@example.test',
          'PRIVATE_ACCOUNT_KEY'
        ]) {
          expect(e.toString(), isNot(contains(secret)));
        }
        expect(transport.ids.toSet(), {e.requestId});
      }
      expect(transport.paths.where((x) => x == '/api/session').length, 1);
      expect(transport.ids.toSet().length, 1);
      expect(transport.ids.first, isNotNull);
      expect(
          transport.paths
              .every((x) => !x.contains('billing') && !x.contains('detect')),
          isTrue);
    });
  }
  for (final entry in {
    'ApiException: 12500: private@example.test': 'google_provider_error',
    'ApiException: 12502: SECRET_TOKEN': 'google_in_progress',
    'ApiException: 4: SECRET_TOKEN': 'google_sign_in_required'
  }.entries) {
    test('native status is safely distinguished ${entry.value}', () async {
      const channel = MethodChannel('plugins.flutter.io/google_sign_in');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'signIn')
          throw PlatformException(code: 'sign_in_failed', message: entry.key);
        return null;
      });
      addTearDown(() => TestDefaultBinaryMessengerBinding
          .instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null));
      final transport = Transport();
      Object? failure;
      try {
        await googleAccountSignIn(
            StyleMuseApi(storage: Memory(), transport: transport));
      } catch (e) {
        failure = e;
      }
      expect(failure, isA<StyleMuseApiException>());
      expect((failure as StyleMuseApiException).code, entry.value);
      expect(failure.toString(), isNot(contains('SECRET_TOKEN')));
      expect(failure.toString(), isNot(contains('private@example.test')));
      expect(transport.paths, isNot(contains('/api/auth/google/android')));
    });
  }
  test(
      'profile failure after verification never bootstraps a fresh anonymous session and carries safe diagnosis',
      () async {
    const channel = MethodChannel('plugins.flutter.io/google_sign_in');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'signIn')
        return {'id': 'fixture', 'email': 'private@example.test'};
      if (call.method == 'getTokens')
        return {'idToken': 'SECRET_FIXTURE_TOKEN'};
      return null;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    final transport = Transport();
    Object? failure;
    try {
      await googleAccountSignIn(
          StyleMuseApi(storage: Memory(), transport: transport));
    } catch (e) {
      failure = e;
    }
    expect(failure, isA<StyleMuseApiException>(),
        reason:
            'authenticated profile failure must not turn into anonymous success');
    expect(transport.paths.where((x) => x == '/api/session').length, 1);
    expect(transport.ids.toSet().length, 1);
    expect(
        transport.ids.first,
        matches(RegExp(
            r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    final diagnostic = failure.toString();
    expect(diagnostic, contains('profile_load'));
    expect(diagnostic, isNot(contains('SECRET_FIXTURE_TOKEN')));
    expect(diagnostic, isNot(contains('private@example.test')));
  });
}
