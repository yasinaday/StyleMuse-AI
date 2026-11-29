import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'ui_api_test.dart' show FixtureTransport, MemorySecure;

void main() {
  for (final balance in [0, 1, 516]) {
    testWidgets('profile $balance tokens shows balance-derived plan',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(430, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final secure = MemorySecure();
      final transport = FixtureTransport({
        '/api/account': {
          'user': {'provider': 'google', 'id': 'fixture-user'},
          'balance': balance,
          // Explicit server plan must not override the displayed balance rule.
          'plan': balance == 0 ? 'Premium plan' : 'Ücretsiz plan',
        },
      });
      final api = StyleMuseApi(storage: secure, transport: transport);
      secure.values['stylemuse.session.${api.baseUrl.host}'] =
          '__Host-stylemuse_session=fixture';
      await tester
          .pumpWidget(StyleMuseApp(store: ClosetStore(memory: true), api: api));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil').last);
      await tester.pumpAndSettle();
      expect(find.text('$balance Stil Jetonu ›'), findsOneWidget);
      expect(find.text(balance == 0 ? 'Ücretsiz plan' : 'Premium plan'),
          findsOneWidget);
      expect(find.text(balance == 0 ? 'Premium plan' : 'Ücretsiz plan'),
          findsNothing);
      expect(transport.paths, isNotEmpty);
      expect(transport.paths.every((path) => path == '/api/account'), isTrue);
    });
  }
}
