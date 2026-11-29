import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stylemuse_ai/admin_page.dart';
import 'admin_native_test.dart' show FakeAdmin;

class DelayedAdmin extends FakeAdmin {
  Completer<Map<String, dynamic>>? pending;
  @override
  Future<Map<String, dynamic>> falCredit() {
    falReads++;
    return (pending = Completer<Map<String, dynamic>>()).future;
  }
}

void main() {
  testWidgets('scrolled provider stays open across delayed read and refresh',
      (t) async {
    await t.binding.setSurfaceSize(const Size(390, 600));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final api = DelayedAdmin();
    await t.pumpWidget(MaterialApp(home: AdminPage(api: api)));
    await t.pumpAndSettle();
    final section = find.text('Sağlayıcı bakiye takibi');
    await t.scrollUntilVisible(section, 180);
    await t.tap(section);
    await t.pump(const Duration(milliseconds: 400));
    final list = find.byType(Scrollable).first;
    final scroll = t.state<ScrollableState>(list).position;
    expect(scroll.pixels, greaterThan(150));
    expect(find.text('Replicate bakiyem'), findsOneWidget);
    expect(find.byKey(const Key('provider-loading')), findsOneWidget);
    final offset = scroll.pixels;
    api.pending!.complete({'available_usd': '12.34'});
    await t.pumpAndSettle();
    expect(find.text('fal.ai · 12,34 USD'), findsOneWidget);
    expect(
        find.text('Replicate (son manuel kayıt) · 5,67 USD'), findsOneWidget);
    expect(scroll.pixels, closeTo(offset, 8));
    await t.tap(find.byTooltip('Durumu yenile'));
    await t.pumpAndSettle();
    expect(find.text('Replicate bakiyem'), findsOneWidget);
    expect(scroll.pixels, closeTo(offset, 8));
    final manual = find.text('fal.ai bakiyesini sorgula');
    await t.ensureVisible(manual);
    await t.pumpAndSettle();
    final manualOffset = scroll.pixels;
    await t.tap(manual);
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('provider-loading')), findsOneWidget);
    expect(scroll.pixels, closeTo(manualOffset, 8));
    api.pending!.complete({'available_usd': '20.25'});
    await t.pumpAndSettle();
    expect(find.text('fal.ai · 20,25 USD'), findsOneWidget);
    expect(scroll.pixels, closeTo(manualOffset, 8));
  });
  testWidgets(
      'history closed on every entry but user expansion survives refresh',
      (t) async {
    final api = FakeAdmin();
    Widget page() => MaterialApp(home: AdminPage(api: api));
    await t.pumpWidget(page());
    await t.pumpAndSettle();
    expect(find.textContaining('failed-job'), findsNothing);
    expect(find.textContaining('job-1'), findsNothing);
    await t.tap(find.text('Başarısız ve yarım kalan işler'));
    await t.pumpAndSettle();
    expect(find.textContaining('failed-job'), findsOneWidget);
    await t.tap(find.byTooltip('Durumu yenile'));
    await t.pumpAndSettle();
    expect(find.textContaining('failed-job'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(page());
    await t.pumpAndSettle();
    expect(find.textContaining('failed-job'), findsNothing);
    expect(find.textContaining('job-1'), findsNothing);
  });
}
