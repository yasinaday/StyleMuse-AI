import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'stylemuse_api.dart';

class NativeSecureStore implements SecureStore {
  const NativeSecureStore();
  static const storage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true));
  @override
  Future<String?> read(String key) => storage.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      storage.write(key: key, value: value);
  @override
  Future<void> delete(String key) => storage.delete(key: key);
}

Future<void> googleAccountSignOut() =>
    GoogleSignIn(scopes: ['email']).signOut();

/// Only fixed stage/code and random attempt UUID are exposed. Never stringify
/// plugin exceptions, HTTP bodies, identity claims or credentials.
class GoogleLoginFailure extends StyleMuseApiException {
  GoogleLoginFailure._(super.code, this.stage, this.requestId, {super.status});
  final String stage;
  final String requestId;
  @override
  String toString() => 'GoogleLoginFailure($stage/$code/$requestId)';
}

String _loginId() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  bytes[6] = (bytes[6] & 15) | 64;
  bytes[8] = (bytes[8] & 63) | 128;
  final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

const _safeLoginCodes = {
  'google_oauth_configuration_error',
  'google_network_error',
  'google_sign_in_failed',
  'google_id_token_unavailable',
  'google_provider_error',
  'google_in_progress',
  'google_sign_in_required',
  'google_internal_error',
  'google_sign_in_not_configured',
  'google_not_configured',
  'google_android_not_configured',
  'google_identity_invalid',
  'unauthorized',
  'origin_not_allowed',
  'api_network_error',
  'api_timeout',
  'invalid_server_response',
  'session_changed',
  'profile_unavailable',
  'session_capacity_reached',
};

Future<Map<String, dynamic>?> googleAccountSignIn(StyleMuseApi api) async {
  final requestId = _loginId();
  var stage = 'configuration';
  try {
    return await api.loginRequest(requestId, () async {
      final account = await api.account();
      final clientId = account['google_client_id'];
      if (clientId is! String || clientId.isEmpty) {
        throw const StyleMuseApiException('google_sign_in_not_configured');
      }
      stage = 'native_token';
      final google = GoogleSignIn(scopes: ['email'], serverClientId: clientId);
      String? idToken;
      try {
        await google.signOut();
        final user = await google.signIn();
        if (user == null) return null;
        final authentication = await user.authentication;
        idToken = authentication.idToken;
      } on PlatformException catch (error) {
        if (error.code == 'sign_in_canceled') return null;
        final nativeStatus = RegExp(r'ApiException:\s*(\d+)\b')
            .firstMatch(error.message ?? '')
            ?.group(1);
        final code = switch (nativeStatus) {
          '10' => 'google_oauth_configuration_error',
          '12500' => 'google_provider_error',
          '12502' => 'google_in_progress',
          '4' => 'google_sign_in_required',
          '7' => 'google_network_error',
          '8' => 'google_internal_error',
          _ => switch (error.code) {
              'network_error' => 'google_network_error',
              'sign_in_required' => 'google_sign_in_required',
              _ => 'google_sign_in_failed',
            },
        };
        throw StyleMuseApiException(code);
      }
      if (idToken == null || idToken.isEmpty) {
        throw const StyleMuseApiException('google_id_token_unavailable');
      }
      stage = 'api_verification';
      await api.signInGoogle(idToken);
      stage = 'profile_load';
      final profile = await api.loginRequest(requestId, api.account,
          authenticatedProfile: true);
      if (profile['user'] is! Map) {
        throw const StyleMuseApiException('profile_unavailable');
      }
      return profile;
    });
  } catch (error) {
    final code =
        error is StyleMuseApiException && _safeLoginCodes.contains(error.code)
            ? error.code
            : 'unknown_error';
    throw GoogleLoginFailure._(code, stage, requestId,
        status: error is StyleMuseApiException ? error.status : null);
  }
}
