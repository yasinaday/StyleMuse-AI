import 'dart:async';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image/image.dart' as img;
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'ui_api_test.dart' show MemorySecure, FixtureTransport;

class HeldTransport extends FixtureTransport {
  HeldTransport(super.replies, this.path, this.fail);
  final String path;
  final bool fail;
  final release = Completer<void>();
  bool waiting = false;
  @override
  Future<ApiResponse> post(
      Uri url, Map<String, String> headers, Map<String, dynamic> body) async {
    if (url.path == path) {
      waiting = true;
      await release.future;
      if (fail) throw const StyleMuseApiException('tryon_failed');
    }
    return super.post(url, headers, body);
  }
}

Badge badge(WidgetTester tester, int tab) =>
    tester.widget<Badge>(find.descendant(
        of: find.byType(NavigationDestination).at(tab),
        matching: find.byType(Badge)));

void main() {
  for (final fail in [false, true]) {
    testWidgets(
        'try-on background ${fail ? 'error' : 'result'} keeps navigation and pink model badge',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final image =
          'data:image/jpeg;base64,${base64Encode(img.encodeJpg(img.Image(width: 40, height: 60)))}';
      final store = ClosetStore(memory: true);
      await store.addGarment(image: image, category: 'Elbise');
      final secure = MemorySecure();
      final transport = HeldTransport({
        '/api/session': {},
        '/api/account': {
          'balance': 1,
          'user': {'provider': 'google', 'id': 'fixture-user'}
        },
        '/api/quote': {
          'quote_id': 'q',
          'style_tokens': 1,
          'estimated_cost_usd': 0.01
        },
        '/api/tryon/sequence': {'total': 1, 'image': image},
      }, '/api/tryon/sequence/advance', fail);
      await tester.pumpWidget(StyleMuseApp(
          store: store,
          api: StyleMuseApi(storage: secure, transport: transport)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mankenim').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('mannequin-suggest')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('tryon-start')));
      await tester.tap(find.byKey(const Key('tryon-start')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(const Key('confirm-tokens')));
      await tester.pump(const Duration(milliseconds: 500));
      expect(transport.waiting, isTrue);
      await tester.tap(find.text('Profil').last);
      await tester.pump(const Duration(milliseconds: 400));
      expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          4);
      transport.release.complete();
      await tester.pumpAndSettle();
      expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          4);
      expect(badge(tester, 3).isLabelVisible, isTrue);
      expect(badge(tester, 3).backgroundColor, const Color(0xFFC42D72));
      if (!fail) expect(store.tryonResult, isNotNull);
      await tester.tap(find.text('Mankenim').last);
      await tester.pumpAndSettle();
      expect(badge(tester, 3).isLabelVisible, isFalse);
      expect(tester.takeException(), isNull);
    });
    testWidgets(
        'extraction background ${fail ? 'error' : 'result'} stays on chosen tab with wardrobe badge',
        (tester) async {
      final secure = MemorySecure();
      secure.values[TokenWorkflowController.pendingKey] = jsonEncode({
        'owner': 'google:fixture-user',
        'action': 'detect',
        'phase': 'submitted',
        'inputs': {'request_id': 'original'}
      });
      final store = ClosetStore(memory: true);
      final transport = HeldTransport({
        '/api/session': {},
        '/api/account': {
          'user': {'provider': 'google', 'id': 'fixture-user'}
        },
        '/api/operations/recover': {
          'state': 'done',
          'result': {'job_id': 'original', 'items': []}
        },
      }, '/api/operations/recover', fail);
      await tester.pumpWidget(StyleMuseApp(
          store: store,
          api: StyleMuseApi(storage: secure, transport: transport)));
      await tester.pump(const Duration(milliseconds: 500));
      expect(transport.waiting, isTrue);
      await tester.tap(find.text('Profil').last);
      await tester.pump(const Duration(milliseconds: 400));
      expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          4);
      transport.release.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('analysis-review')), findsNothing);
      expect(badge(tester, 1).isLabelVisible, isTrue);
      expect(badge(tester, 3).isLabelVisible, isFalse);
      if (!fail) expect(store.review?['job_id'], 'original');
      await tester.tap(find.text('Giysiler').last);
      await tester.pumpAndSettle();
      expect(badge(tester, 1).isLabelVisible, isFalse);
      expect(tester.takeException(), isNull);
    });
  }
}
