import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:stylemuse_ai/photo_crop.dart';
import 'package:image/image.dart' as img;

void main() {
  for (final dims in [(180, 300), (300, 180)]) {
    for (final transformed in [false, true]) {
      testWidgets(
          'saved pixels match visible ${dims.$1}x${dims.$2} focal zoom/pan=$transformed',
          (t) async {
        final source = img.Image(width: dims.$1, height: dims.$2);
        for (final p in source) {
          p.setRgb(p.x * 255 ~/ source.width, p.y * 255 ~/ source.height, 40);
        }
        final bytes = Uint8List.fromList(img.encodePng(source));
        Uint8List? saved;
        await t.pumpWidget(MaterialApp(
            home: Builder(
                builder: (context) => Scaffold(
                    body: FilledButton(
                        onPressed: () async {
                          saved = await Navigator.push<Uint8List>(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => PhotoCropPage(
                                      bytes: bytes, tr: (s) => s)));
                        },
                        child: const Text('open'))))));
        await t.tap(find.text('open'));
        await t.pumpAndSettle();
        if (transformed) {
          final rect = t.getRect(find.byType(InteractiveViewer));
          final focal =
              rect.topLeft + Offset(rect.width * .35, rect.height * .65);
          final a = await t.createGesture(pointer: 11),
              b = await t.createGesture(pointer: 12);
          await a.down(focal + const Offset(-12, 0));
          await b.down(focal + const Offset(12, 0));
          await t.pump();
          await a.moveBy(const Offset(-35, -15));
          await b.moveBy(const Offset(35, 15));
          await t.pump();
          await a.up();
          await b.up();
          await t.pumpAndSettle();
          await t.drag(find.byType(InteractiveViewer), const Offset(18, -14));
          await t.pumpAndSettle();
        }
        final viewer =
            t.widget<InteractiveViewer>(find.byType(InteractiveViewer));
        final matrix = viewer.transformationController!.value.clone();
        final viewport = t.getSize(find.byType(InteractiveViewer));
        final zoom = matrix.getMaxScaleOnAxis();
        if (transformed) expect(zoom, greaterThan(1.2));
        final left = (-matrix.storage[12] / zoom) * dims.$1 / viewport.width;
        final top = (-matrix.storage[13] / zoom) * dims.$2 / viewport.height;
        await t.tap(find.byKey(const Key('crop-confirm')));
        for (var i = 0; i < 150 && saved == null; i++) {
          await t.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)));
          await t.pumpAndSettle();
        }
        expect(saved, isNotNull);
        final output = img.decodeJpg(saved!)!;
        expect(output.width, closeTo(dims.$1 / zoom, 1));
        expect(output.height, closeTo(dims.$2 / zoom, 1));
        for (final fraction in [.1, .5, .9]) {
          final pixel = output.getPixel((output.width * fraction).floor(),
              (output.height * fraction).floor());
          final expectedX =
              (left + output.width * fraction).clamp(0, dims.$1 - 1);
          final expectedY =
              (top + output.height * fraction).clamp(0, dims.$2 - 1);
          expect(pixel.r, closeTo(expectedX * 255 / dims.$1, 5),
              reason: 'visible x landmark at $fraction');
          expect(pixel.g, closeTo(expectedY * 255 / dims.$2, 5),
              reason: 'visible y landmark at $fraction');
        }
      });
    }
  }
  testWidgets(
      'crop initially contains whole portrait and landscape without slider or scroll parent',
      (t) async {
    for (final dims in [(120, 240), (240, 120)]) {
      final bytes = Uint8List.fromList(
          img.encodePng(img.Image(width: dims.$1, height: dims.$2)));
      await t.pumpWidget(
          MaterialApp(home: PhotoCropPage(bytes: bytes, tr: (s) => s)));
      await t.pumpAndSettle();
      expect(find.text('Yakınlaştır'), findsNothing);
      expect(find.byType(Slider), findsNothing);
      final image = t.widget<Image>(find.byType(Image));
      expect(image.fit, BoxFit.contain);
      expect(
          find.ancestor(
              of: find.byType(InteractiveViewer),
              matching: find.byType(Scrollable)),
          findsNothing);
      final viewport = t.getSize(find.byType(InteractiveViewer));
      expect(
          viewport.width / viewport.height, closeTo(dims.$1 / dims.$2, .001));
      final viewer =
          t.widget<InteractiveViewer>(find.byType(InteractiveViewer));
      final before = viewer.transformationController!.value.clone();
      final center = t.getCenter(find.byType(InteractiveViewer));
      final a = await t.createGesture(pointer: 1);
      final b = await t.createGesture(pointer: 2);
      await a.down(center + const Offset(-20, -15));
      await b.down(center + const Offset(20, 15));
      await t.pump();
      await a.moveBy(const Offset(-35, -25));
      await b.moveBy(const Offset(35, 25));
      await t.pump();
      await a.up();
      await b.up();
      await t.pumpAndSettle();
      expect(viewer.transformationController!.value.getMaxScaleOnAxis(),
          greaterThan(before.getMaxScaleOnAxis()));
      final tx = viewer.transformationController!.value.storage[12];
      await t.drag(find.byType(InteractiveViewer), const Offset(15, 10));
      await t.pumpAndSettle();
      expect(viewer.transformationController!.value.storage[12], isNot(tx));
      await t.pumpWidget(const SizedBox());
    }
  });
}
