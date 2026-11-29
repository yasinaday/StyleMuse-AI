import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/stylemuse_api.dart';
import 'package:stylemuse_ai/localization.dart';
import 'ui_api_test.dart' show MemorySecure, FixtureTransport;

void main() {
  for (final size in [const Size(320, 680), const Size(800, 1100)]) {
    testWidgets(
        'installed 0.1.1 (12) follows real locale dropdown and backup route at $size',
        (tester) async {
      await tester.binding.setSurfaceSize(size);
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      PackageInfo.setMockInitialValues(
          appName: 'StyleMuse',
          packageName: 'com.adysoft.stylemuseai',
          version: '0.1.1',
          buildNumber: '12',
          buildSignature: '');
      final transport = FixtureTransport({});
      await tester.pumpWidget(StyleMuseApp(
          store: ClosetStore(memory: true),
          api: StyleMuseApi(storage: MemorySecure(), transport: transport)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Profil').last);
      await tester.pumpAndSettle();
      for (final entry in const {
        'tr': '🇹🇷 Türkçe',
        'en': '🇬🇧 English',
        'de': '🇩🇪 Deutsch',
        'ru': '🇷🇺 Русский',
        'ar': '🇸🇦 العربية',
        'fr': '🇫🇷 Français',
        'hi': '🇮🇳 हिन्दी',
        'zh': '🇨🇳 简体中文',
        'ja': '🇯🇵 日本語'
      }.entries) {
        final dropdown = find.byKey(const Key('app-language'));
        await tester.ensureVisible(dropdown);
        await tester.pumpAndSettle();
        await tester.tap(dropdown);
        await tester.pumpAndSettle();
        final option = find.text(entry.value).last;
        await tester.ensureVisible(option);
        await tester.pumpAndSettle();
        await tester.tap(option);
        await tester.pumpAndSettle();
        final version = find
            .text('${translate('Uygulama sürümü', entry.key)} · 0.1.1 (12)');
        expect(version, findsOneWidget);
        await tester.ensureVisible(version);
        await tester.pumpAndSettle();
        final backup = find.text(translate('Veri yedekleme', entry.key));
        expect(tester.getTopLeft(version).dy,
            greaterThan(tester.getTopLeft(backup).dy));
        await tester.ensureVisible(backup);
        await tester.pumpAndSettle();
        await tester.tap(backup);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(version, findsOneWidget);
        expect(tester.takeException(), isNull);
      }
      expect(transport.paths, isEmpty);
    });
  }
  testWidgets(
      'empty installed metadata stays explicitly unknown, never pubspec fallback',
      (tester) async {
    PackageInfo.setMockInitialValues(
        appName: 'StyleMuse',
        packageName: 'com.adysoft.stylemuseai',
        version: '',
        buildNumber: '',
        buildSignature: '');
    await tester.pumpWidget(StyleMuseApp(
        store: ClosetStore(memory: true),
        api: StyleMuseApi(
            storage: MemorySecure(), transport: FixtureTransport({}))));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    expect(find.text('Uygulama sürümü · Bilinmiyor'), findsOneWidget);
    expect(find.textContaining('0.1.1'), findsNothing);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
      'signed-out profile shows installed package version below backup without network',
      (tester) async {
    PackageInfo.setMockInitialValues(
        appName: 'StyleMuse',
        packageName: 'com.adysoft.stylemuseai',
        version: '7.8.9',
        buildNumber: '432',
        buildSignature: '');
    final transport = FixtureTransport({});
    await tester.pumpWidget(StyleMuseApp(
        store: ClosetStore(memory: true),
        api: StyleMuseApi(storage: MemorySecure(), transport: transport)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    final version = find.text('Uygulama sürümü · 7.8.9 (432)');
    expect(version, findsOneWidget);
    await tester.ensureVisible(version);
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(version).dy,
        greaterThan(tester.getTopLeft(find.text('Veri yedekleme')).dy));
    expect(find.text('Google ile giriş yap'), findsOneWidget);
    expect(transport.paths, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
