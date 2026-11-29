import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stylemuse_ai/closet.dart';
import 'package:stylemuse_ai/profile_editor.dart';

Future<void> capture(WidgetTester tester, String name) async {
  if (Platform.environment['STYLEMUSE_RENDER_DIR'] == null) return;
  final boundary = tester
      .firstRenderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary));
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await File('${Platform.environment['STYLEMUSE_RENDER_DIR']}/$name.png')
        .writeAsBytes(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  testWidgets('avatar and name share a row with one existing picker action',
      (tester) async {
    var picks = 0;
    await tester.pumpWidget(MaterialApp(
        home: ProfileEditor(
            store: ClosetStore(memory: true),
            personal: true,
            combined: true,
            pickPhoto: () async {
              picks++;
              return null;
            })));
    await tester.pumpAndSettle();
    final avatar = find.byKey(const Key('profile-avatar'));
    final name = find.byKey(const Key('profile-name'));
    expect(avatar, findsOneWidget);
    expect(tester.getSize(avatar), const Size(56, 56));
    expect(tester.getRect(avatar).overlaps(tester.getRect(name)), isFalse);
    expect((tester.getCenter(avatar).dy - tester.getCenter(name).dy).abs(),
        lessThan(16));
    expect(find.text('Profil fotoğrafını değiştir'), findsNothing);
    await tester.tap(avatar);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-avatar-pencil')));
    await tester.pumpAndSettle();
    expect(picks, 2);
    for (final key in ['name', 'height', 'weight']) {
      final field = tester.widget<TextField>(find.descendant(
          of: find.byKey(Key('profile-$key')),
          matching: find.byType(TextField)));
      expect(field.decoration?.counterText, '');
      expect(field.maxLength, key == 'name' ? 80 : 6);
    }
  });
  for (final scale in [1.0, 2.0]) {
    testWidgets(
        'small phone scale $scale keeps measurements and last field above Save',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(MaterialApp(
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.linear(scale),
                  viewInsets: const EdgeInsets.only(bottom: 160)),
              child: child!),
          home: ProfileEditor(
              store: ClosetStore(memory: true),
              personal: true,
              combined: true)));
      await tester.pumpAndSettle();
      await capture(tester, 'profile-320-scale-$scale-top');
      final height = find.byKey(const Key('profile-height'));
      final weight = find.byKey(const Key('profile-weight'));
      await tester.ensureVisible(weight);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(weight).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(height).dy));
      final size = find.byType(DropdownButtonFormField<String>).last;
      await tester.scrollUntilVisible(size, 100,
          scrollable: find
              .descendant(
                  of: find.byType(ListView), matching: find.byType(Scrollable))
              .first);
      await tester.ensureVisible(size);
      await tester.pumpAndSettle();
      expect(
          tester.getBottomLeft(size).dy,
          lessThan(
              tester.getTopLeft(find.byKey(const Key('save-profile'))).dy));
      await capture(tester, 'profile-320-scale-$scale-bottom');
      expect(tester.takeException(), isNull);
    });
  }
}
