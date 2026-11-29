import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse_ai/admin_page.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'package:stylemuse_ai/admin_api.dart';

class FakeAdmin implements AdminApi {
  int reads = 0;
  int falReads = 0, replicateReads = 0;
  bool denied = false;
  @override
  Future<Map<String, dynamic>> overview() async {
    if (denied)
      throw const StyleMuseApiException('token_load_admin_only', status: 403);
    reads++;
    return {
      'jobs': [
        {'id': 'failed-job', 'state': 'failed'},
        {
          'id': 'job-1',
          'state': 'done',
          'items': [
            {'id': 'blouse-1', 'category': 'top'}
          ]
        }
      ],
      'settings': {'inference_enabled': false}
    };
  }

  @override
  Future<Map<String, dynamic>> falCredit() async {
    falReads++;
    return {'available_usd': '12.34'};
  }

  @override
  Future<Map<String, dynamic>> replicateCredit() async {
    replicateReads++;
    return {'available_usd': '5.67'};
  }

  @override
  Future<Map<String, dynamic>> recordReplicateCredit(
          String amount, String id) async =>
      {};
  @override
  Future<Map<String, dynamic>> requestTokens(int amount) async =>
      {'request_id': 'request'};
  @override
  Future<Map<String, dynamic>> confirmTokens(String id, String code) async =>
      {'balance': 3};
}

void main() {
  testWidgets('provider billing buttons open exact HTTPS destinations',
      (tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(MaterialApp(
        home: AdminPage(
      api: FakeAdmin(),
      openUrl: (uri) async {
        opened.add(uri);
        return true;
      },
    )));
    await tester.pumpAndSettle();
    final section = find.text('Sağlayıcı bakiye takibi');
    await tester.scrollUntilVisible(section, 350);
    await tester.tap(section);
    await tester.pumpAndSettle();
    for (final label in ['Replicate bakiyem', 'fal.ai bakiyem']) {
      final button = find.text(label);
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
    }
    expect(opened.map((uri) => uri.toString()), [
      'https://replicate.com/account/billing',
      'https://fal.ai/dashboard/billing',
    ]);
  });
  testWidgets('provider balances load only when their section opens',
      (tester) async {
    final api = FakeAdmin();
    await tester.pumpWidget(MaterialApp(home: AdminPage(api: api)));
    await tester.pumpAndSettle();
    expect(api.falReads, 0);
    expect(api.replicateReads, 0);
    final section = find.text('Sağlayıcı bakiye takibi');
    await tester.scrollUntilVisible(section, 350);
    await tester.tap(section);
    await tester.pumpAndSettle();
    expect(api.falReads, 1);
    expect(api.replicateReads, 1);
    expect(find.text('fal.ai · 12,34 USD'), findsOneWidget);
    expect(
        find.text('Replicate (son manuel kayıt) · 5,67 USD'), findsOneWidget);
    await tester.ensureVisible(section);
    await tester.tap(section);
    await tester.pumpAndSettle();
    expect(api.falReads, 1);
    await tester.tap(section);
    await tester.pumpAndSettle();
    expect(api.falReads, 2);
    expect(api.replicateReads, 2);
  });
  testWidgets('admin page fetches safe history and reveals native job details',
      (tester) async {
    final api = FakeAdmin();
    await tester.pumpWidget(MaterialApp(home: AdminPage(api: api)));
    await tester.pumpAndSettle();
    expect(api.reads, 1);
    expect(find.text('Yönetici ayarları ve bildirimler'), findsOneWidget);
    expect(find.text('Başarısız ve yarım kalan işler'), findsOneWidget);
    await tester.tap(find.text('Analiz geçmişi ve iş ayrıntıları'));
    await tester.pumpAndSettle();
    expect(find.textContaining('job-1'), findsOneWidget);
    await tester.tap(find.textContaining('job-1'));
    await tester.pumpAndSettle();
    expect(find.textContaining('blouse-1'), findsOneWidget);
  });
  testWidgets('revoked admin clears previously visible diagnostics',
      (tester) async {
    final api = FakeAdmin();
    await tester.pumpWidget(MaterialApp(home: AdminPage(api: api)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Analiz geçmişi ve iş ayrıntıları'));
    await tester.pumpAndSettle();
    expect(find.textContaining('job-1'), findsOneWidget);
    api.denied = true;
    await tester.tap(find.byTooltip('Durumu yenile'));
    await tester.pumpAndSettle();
    expect(find.textContaining('job-1'), findsNothing);
    expect(find.textContaining('doğrulanmış yönetici oturumu'), findsOneWidget);
  });
}
