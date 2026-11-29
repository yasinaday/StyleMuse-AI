import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image/image.dart' as img;
import 'package:stylemuse_ai/main.dart';
import 'package:stylemuse_ai/closet.dart';

void main() {
  testWidgets('garment card category uses a single ellipsized line',
      (tester) async {
    final store = ClosetStore(memory: true);
    await store.addGarment(
        image:
            'data:image/png;base64,${base64Encode(img.encodePng(img.Image(width: 20, height: 20)))}',
        category: 'Üst giyim');
    await tester.pumpWidget(StyleMuseApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Giysiler').last);
    await tester.pumpAndSettle();
    final tile = find.ancestor(
        of: find.byKey(const Key('garment-menu-0')),
        matching: find.byType(ListTile));
    final title = tester.widget<ListTile>(tile).title!;
    expect(title, isA<Text>());
    expect((title as Text).maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
  });
  testWidgets(
      'combined profile is reachable without login and saves measurements',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(430, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final store = ClosetStore(memory: true);
    await tester.pumpWidget(StyleMuseApp(store: store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Stil Profilim ve Bilgilerim'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('profile-height')), findsOneWidget);
    expect(find.byKey(const Key('profile-name')), findsNothing);
    await tester.enterText(find.byKey(const Key('profile-height')), '172');
    await tester.tap(find.byKey(const Key('save-profile')));
    await tester.pumpAndSettle();
    expect(store.profile['height'], '172');
  });
}
