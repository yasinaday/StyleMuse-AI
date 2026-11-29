import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'package:stylemuse_ai/localization.dart';
import 'locale_navigation_regression_test.dart' show languageNames;
import 'crop_test_helpers.dart';
import 'ui_api_test.dart' show FixtureTransport, MemorySecure;

final bytes =
    Uint8List.fromList(img.encodeJpg(img.Image(width: 40, height: 60)));
final data = 'data:image/jpeg;base64,${base64Encode(bytes)}';
Map<String, dynamic> account(int balance) => {
      'balance': balance,
      'user': {'provider': 'google', 'id': 'redirect-user'}
    };
Future<void> analysisPreview(WidgetTester tester, FixtureTransport transport,
    {ClosetStore? store, MemorySecure? secure}) async {
  await tester.binding.setSurfaceSize(const Size(430, 1000));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(StyleMuseApp(
      store: store ?? ClosetStore(memory: true),
      api:
          StyleMuseApi(storage: secure ?? MemorySecure(), transport: transport),
      pickPhoto: (_) async => bytes));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Giysiler').last);
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('extract-photo')));
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.photo_library_outlined));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('crop-confirm')));
  await waitForCropReturn(tester, find.text('AI ile analiz et'));
}

class FaultTransport extends FixtureTransport {
  FaultTransport(
      {this.path = '/api/quote', this.status = 402, required this.payload})
      : super({
          '/api/session': {},
          '/api/account': account(20),
          '/api/quote': {
            'quote_id': 'q',
            'style_tokens': 1,
            'estimated_cost_usd': 0.01
          }
        });
  final String path;
  final int status;
  final Map<String, dynamic> payload;
  @override
  Future<ApiResponse> post(
      Uri url, Map<String, String> headers, Map<String, dynamic> body) async {
    if (url.path == path) {
      paths.add(url.path);
      bodies.putIfAbsent(url.path, () => []).add(Map.of(body));
      return ApiResponse(status, payload);
    }
    return super.post(url, headers, body);
  }
}

class DelayedAccountTransport extends FixtureTransport {
  DelayedAccountTransport()
      : super({'/api/session': {}, '/api/auth/logout': {}});
  final response = Completer<ApiResponse>();
  @override
  Future<ApiResponse> post(
      Uri url, Map<String, String> headers, Map<String, dynamic> body) {
    if (url.path == '/api/account') {
      paths.add(url.path);
      return response.future;
    }
    return super.post(url, headers, body);
  }
}

void main() {
  testWidgets('local outfit recommendations remain free and never open top-up',
      (tester) async {
    final store = ClosetStore(memory: true);
    await store.addGarment(image: data, category: 'Elbise');
    final transport = FixtureTransport({});
    await tester.pumpWidget(StyleMuseApp(
        store: store,
        api: StyleMuseApi(storage: MemorySecure(), transport: transport)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kombinler').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bana fikir ver'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('outfit-recommendations')), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(transport.paths, isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'sequence advance token rejection opens existing top-up without retry',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = ClosetStore(memory: true);
    await store.addGarment(image: data, category: 'Elbise');
    final transport = FaultTransport(
        path: '/api/tryon/sequence/advance',
        payload: {'detail': 'style_tokens_empty'});
    transport.replies['/api/tryon/sequence'] = {'total': 1, 'image': data};
    transport.replies['/api/tryon/sequence/status'] = {
      'state': 'ready',
      'completed': 0,
      'total': 1
    };
    await tester.pumpWidget(StyleMuseApp(
        store: store,
        api: StyleMuseApi(storage: MemorySecure(), transport: transport)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mankenim').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mannequin-suggest')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('tryon-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tryon-start')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(const Key('confirm-tokens')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
        find.byWidgetPredicate((w) =>
            w.key == const Key('purchase-disabled') ||
            w.key == const Key('purchase-login')),
        findsOneWidget);
    expect(transport.paths.where((p) => p == '/api/tryon/sequence/advance'),
        hasLength(1));
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();
    expect(transport.paths.where((p) => p == '/api/tryon/sequence/advance'),
        hasLength(1));
    expect(store.items, hasLength(1));
    transport.replies['/api/account'] = account(0);
    await tester.ensureVisible(find.byKey(const Key('tryon-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tryon-start')));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
        find.byWidgetPredicate((w) =>
            w.key == const Key('purchase-disabled') ||
            w.key == const Key('purchase-login')),
        findsOneWidget);
    expect(transport.paths.where((p) => p == '/api/tryon/sequence/advance'),
        hasLength(1));
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();
  });
  testWidgets(
      'logout during multi-garment consent prevents sequence submission',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = ClosetStore(memory: true);
    await store.addGarment(image: data, category: 'Üst giyim');
    await store.addGarment(image: data, category: 'Alt giyim');
    final transport = FixtureTransport({
      '/api/session': {},
      '/api/auth/logout': {},
      '/api/account': account(2),
      '/api/quote': {
        'quote_id': 'q',
        'style_tokens': 2,
        'estimated_cost_usd': 0.02
      },
      '/api/tryon/sequence': {'total': 2, 'image': data}
    });
    await tester.pumpWidget(StyleMuseApp(
        store: store,
        api: StyleMuseApi(storage: MemorySecure(), transport: transport)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mankenim').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mannequin-suggest')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('tryon-start')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tryon-start')));
    await tester.pump(const Duration(milliseconds: 500));
    final dynamic shell = tester.state(find.byType(StyleMuseShell));
    await (shell.api as StyleMuseApi).logout();
    await tester.tap(find.byKey(const Key('confirm-tokens')));
    await tester.pumpAndSettle();
    expect(transport.paths.where((p) => p == '/api/tryon/sequence'), isEmpty);
    expect(
        find.byWidgetPredicate((w) =>
            w.key == const Key('purchase-disabled') ||
            w.key == const Key('purchase-login')),
        findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'logout while analysis consent is open prevents old paid continuation',
      (tester) async {
    final transport = FixtureTransport({
      '/api/session': {},
      '/api/auth/logout': {},
      '/api/account': account(1),
      '/api/quote': {
        'quote_id': 'q',
        'style_tokens': 1,
        'estimated_cost_usd': 0.01
      },
      '/api/detect': {'job_id': 'done', 'items': []}
    });
    await analysisPreview(tester, transport);
    await tester.tap(find.text('AI ile analiz et'));
    await tester.pump(const Duration(milliseconds: 500));
    final dynamic shell = tester.state(find.byType(StyleMuseShell));
    await (shell.api as StyleMuseApi).logout();
    await tester.tap(find.byKey(const Key('confirm-tokens')));
    await tester.pumpAndSettle();
    expect(transport.paths.where((p) => p == '/api/detect'), isEmpty);
    expect(
        find.byWidgetPredicate((w) =>
            w.key == const Key('purchase-disabled') ||
            w.key == const Key('purchase-login')),
        findsNothing);
  });
  testWidgets('old account late zero balance cannot redirect after logout',
      (tester) async {
    final transport = DelayedAccountTransport();
    await analysisPreview(tester, transport);
    await tester.tap(find.text('AI ile analiz et'));
    await tester.pump();
    final dynamic shell = tester.state(find.byType(StyleMuseShell));
    await (shell.api as StyleMuseApi).logout();
    transport.response.complete(ApiResponse(200, account(0)));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
    expect(
        transport.paths.where((p) => p == '/api/detect' || p == '/api/quote'),
        isEmpty);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'sufficient analysis explicitly confirms and submits exactly once',
      (tester) async {
    final transport = FixtureTransport({
      '/api/session': {},
      '/api/account': account(1),
      '/api/quote': {
        'quote_id': 'q',
        'style_tokens': 1,
        'estimated_cost_usd': 0.01
      },
      '/api/detect': {
        'job_id': 'done',
        'items': [
          {'id': 'a', 'category': 'Elbise', 'image': data}
        ]
      }
    });
    await analysisPreview(tester, transport);
    await tester.tap(find.text('AI ile analiz et'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(transport.paths.where((p) => p == '/api/detect'), isEmpty);
    expect(
        find.byWidgetPredicate((w) =>
            w.key == const Key('purchase-disabled') ||
            w.key == const Key('purchase-login')),
        findsNothing);
    await tester.tap(find.byKey(const Key('confirm-tokens')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('analysis-review')), findsOneWidget);
    expect(transport.paths.where((p) => p == '/api/detect'), hasLength(1));
    expect(
        find.byWidgetPredicate((w) =>
            w.key == const Key('purchase-disabled') ||
            w.key == const Key('purchase-login')),
        findsNothing);
    expect(tester.takeException(), isNull);
  });
  for (final language in appLanguages) {
    testWidgets(
        '$language actual analysis redirect uses current settings locale',
        (tester) async {
      final store = ClosetStore(memory: true);
      final transport =
          FixtureTransport({'/api/session': {}, '/api/account': account(0)});
      await analysisPreview(tester, transport, store: store);
      await tester.tap(find.text('Profil').last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
          find.byKey(const Key('app-language')), 160,
          scrollable: find.descendant(
              of: find.byKey(const Key('profile-page')),
              matching: find.byType(Scrollable)));
      await tester.tap(find.byKey(const Key('app-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(languageNames[language]!).last);
      await tester.pumpAndSettle();
      expect(store.language, language);
      await tester.tap(find.text(translate('Giysiler', language)).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text(translate('AI ile analiz et', language)));
      await tester.pumpAndSettle();
      expect(find.text(translate('Stil Jetonu Al', language)), findsOneWidget);
      expect(
          find.text(
              translate('Satın alma henüz kullanıma açık değil.', language)),
          findsOneWidget);
      expect(
          find.byWidgetPredicate((w) =>
              w.key == const Key('purchase-disabled') ||
              w.key == const Key('purchase-login')),
          findsOneWidget);
      final next = language == 'en' ? 'tr' : 'en';
      await store.updateProfile({}, language: next);
      await tester.pumpAndSettle();
      expect(find.text(translate('Stil Jetonu Al', next)), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();
      expect(find.text(translate('AI ile analiz et', next)), findsOneWidget);
      expect(transport.paths.where((p) => p == '/api/detect'), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
  for (final failure in [
    (402, 'provider_credit_insufficient'),
    (402, 'provider_credit_unavailable'),
    (502, 'api_network_error'),
    (401, 'sign_in_required'),
    (409, 'pending_operation_requires_recovery'),
    (402, 'server_error'),
    (403, 'insufficient_tokens'),
  ]) {
    testWidgets('${failure.$2}/${failure.$1} does not redirect or submit',
        (tester) async {
      final transport =
          FaultTransport(status: failure.$1, payload: {'detail': failure.$2});
      await analysisPreview(tester, transport);
      await tester.tap(find.text('AI ile analiz et'));
      await tester.pumpAndSettle();
      expect(
          find.byWidgetPredicate((w) =>
              w.key == const Key('purchase-disabled') ||
              w.key == const Key('purchase-login')),
          findsNothing);
      expect(find.byType(Dialog), findsNothing);
      expect(transport.paths.where((p) => p == '/api/detect'), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('late insufficient balance after disposal does not open a route',
      (tester) async {
    final transport = DelayedAccountTransport();
    await analysisPreview(tester, transport);
    await tester.tap(find.text('AI ile analiz et'));
    await tester.pump();
    await tester.pumpWidget(const MaterialApp(home: Text('replacement')));
    transport.response.complete(ApiResponse(200, account(0)));
    await tester.pumpAndSettle();
    expect(find.text('replacement'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(tester.takeException(), isNull);
    expect(transport.paths.where((p) => p == '/api/detect'), isEmpty);
  });
  for (final code in ['style_tokens_empty', 'insufficient_tokens']) {
    testWidgets(
        'server $code at paid submit opens purchase once and never retries',
        (tester) async {
      final transport =
          FaultTransport(path: '/api/detect', payload: {'error': code});
      final secure = MemorySecure();
      await analysisPreview(tester, transport, secure: secure);
      await tester.tap(find.text('AI ile analiz et'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('confirm-tokens')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(
          find.byWidgetPredicate((w) =>
              w.key == const Key('purchase-disabled') ||
              w.key == const Key('purchase-login')),
          findsOneWidget);
      expect(transport.paths.where((p) => p == '/api/detect'), hasLength(1));
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pump(const Duration(milliseconds: 500));
      expect(transport.paths.where((p) => p == '/api/detect'), hasLength(1));
      expect(secure.values.containsKey(TokenWorkflowController.pendingKey),
          isTrue);
      expect(find.text('AI ile analiz et'), findsOneWidget);
    });
  }
  testWidgets(
      'structured nested server token rejection redirects before paid submit',
      (tester) async {
    final transport = FaultTransport(payload: {
      'detail': {'code': 'insufficient_tokens'}
    });
    await analysisPreview(tester, transport);
    await tester.tap(find.text('AI ile analiz et'));
    await tester.pumpAndSettle();
    expect(
        find.byWidgetPredicate((w) =>
            w.key == const Key('purchase-disabled') ||
            w.key == const Key('purchase-login')),
        findsOneWidget);
    expect(transport.paths.where((p) => p == '/api/detect'), isEmpty);
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();
  });
  testWidgets('concurrent typed failures open only one purchase dialog',
      (tester) async {
    await tester.pumpWidget(StyleMuseApp(store: ClosetStore(memory: true)));
    await tester.pumpAndSettle();
    final dynamic shell = tester.state(find.byType(StyleMuseShell));
    final Future<bool> first = shell
        .handleTokenFailure(const StyleMuseApiException('style_tokens_empty'));
    final Future<bool> second = shell.handleTokenFailure(
        const StyleMuseApiException('insufficient_tokens', status: 402));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog, skipOffstage: false), findsOneWidget);
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();
    expect(await first, isTrue);
    expect(await second, isTrue);
    expect(find.byType(Dialog, skipOffstage: false), findsNothing);
  });
  for (final count in [1, 2]) {
    for (final server in [false, true]) {
      testWidgets(
          '${server ? 'server' : 'zero-token'} $count garment try-on redirects and keeps selection',
          (tester) async {
        await tester.binding.setSurfaceSize(const Size(430, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final store = ClosetStore(memory: true);
        await store.addGarment(
            image: data, category: count == 1 ? 'Elbise' : 'Üst giyim');
        if (count == 2)
          await store.addGarment(image: data, category: 'Alt giyim');
        final secure = MemorySecure();
        final transport = server
            ? FaultTransport(payload: {'error': 'insufficient_tokens'})
            : FixtureTransport(
                {'/api/session': {}, '/api/account': account(0)});
        await tester.pumpWidget(StyleMuseApp(
            store: store,
            api: StyleMuseApi(storage: secure, transport: transport)));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Mankenim').last);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('mannequin-suggest')));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(const Key('tryon-start')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('tryon-start')));
        await tester.pump(const Duration(milliseconds: 500));
        expect(
            find.byWidgetPredicate((w) =>
                w.key == const Key('purchase-disabled') ||
                w.key == const Key('purchase-login')),
            findsOneWidget);
        expect(transport.paths.where((p) => p.contains('tryon')), isEmpty);
        expect(transport.paths.where((p) => p == '/api/quote'),
            hasLength(server ? 1 : 0));
        await tester.tap(find.byIcon(Icons.close).last);
        await tester.pumpAndSettle();
        expect(
            tester
                .widget<FilledButton>(find.byKey(const Key('tryon-start')))
                .onPressed,
            isNotNull);
        expect(secure.values.containsKey('stylemuse.tryon.run'), isFalse);
        expect(store.items, hasLength(count));
        expect(tester.takeException(), isNull);
      });
    }
  }
  testWidgets(
      'zero-token analysis opens existing purchase UI and dismiss preserves preview',
      (tester) async {
    final secure = MemorySecure();
    final transport =
        FixtureTransport({'/api/session': {}, '/api/account': account(0)});
    await analysisPreview(tester, transport, secure: secure);
    await tester.tap(find.text('AI ile analiz et'));
    await tester.pumpAndSettle();
    expect(
        find.byWidgetPredicate((w) =>
            w.key == const Key('purchase-disabled') ||
            w.key == const Key('purchase-login')),
        findsOneWidget);
    expect(
        transport.paths.where((p) => p == '/api/quote' || p == '/api/detect'),
        isEmpty);
    await tester.tap(find.byIcon(Icons.close).last);
    await tester.pumpAndSettle();
    expect(find.text('AI ile analiz et'), findsOneWidget);
    expect(
        secure.values.containsKey(TokenWorkflowController.pendingKey), isFalse);
    expect(transport.paths.where((p) => p == '/api/detect'), isEmpty);
    expect(tester.takeException(), isNull);
  });
  for (final server in [false, true]) {
    testWidgets(
        '${server ? 'server' : 'zero-token'} enhancement opens purchase UI preserving review selection',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(600, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final store = ClosetStore(memory: true);
      await store.saveReview({
        'job_id': 'review-job',
        'sourceImage': data,
        'items': [
          {'id': 'part-1', 'image': data, 'category': 'Elbise'}
        ]
      });
      final transport = server
          ? FaultTransport(payload: {'detail': 'style_tokens_empty'})
          : FixtureTransport({'/api/session': {}, '/api/account': account(0)});
      await tester.pumpWidget(StyleMuseApp(
          store: store,
          api: StyleMuseApi(storage: MemorySecure(), transport: transport)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Giysiler').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('extract-photo')));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Checkbox).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seçilen parçaları incele'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('enhance-analysis')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(
          find.byWidgetPredicate((w) =>
              w.key == const Key('purchase-disabled') ||
              w.key == const Key('purchase-login')),
          findsOneWidget);
      expect(transport.paths.where((p) => p == '/api/generate'), isEmpty);
      expect(transport.paths.where((p) => p == '/api/quote'),
          hasLength(server ? 1 : 0));
      await tester.tap(find.byIcon(Icons.close).last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('review-category-0')), findsOneWidget);
      expect(store.review!['job_id'], 'review-job');
      expect(find.byKey(const Key('enhance-analysis')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
