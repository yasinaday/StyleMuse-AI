import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stylemuse_ai/installed_version_row.dart';

void main() {
  const channel = MethodChannel('dev.fluttercommunity.plus/package_info');
  testWidgets(
      'unavailable installed metadata is explicit unknown and never leaks native error',
      (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (_) async {
      throw PlatformException(
          code: 'unavailable', message: 'PRIVATE_NATIVE_ERROR');
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: InstalledVersionRow())));
    await tester.pumpAndSettle();
    expect(find.text('Uygulama sürümü · Bilinmiyor'), findsOneWidget);
    expect(find.textContaining('PRIVATE'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'late installed package response after disposal never calls setState',
      (tester) async {
    final pending = Completer<Map<String, dynamic>>();
    var reads = 0;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (_) {
      reads++;
      return pending.future;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: InstalledVersionRow())));
    await tester.pump();
    expect(reads, 1);
    await tester.pumpWidget(const SizedBox());
    pending.complete({
      'appName': 'StyleMuse',
      'packageName': 'com.adysoft.stylemuseai',
      'version': '9.9.9',
      'buildNumber': '999'
    });
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(InstalledVersionRow), findsNothing);
  });
}
