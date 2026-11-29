import 'package:flutter/foundation.dart' show compute;
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:material_ui/material_ui.dart';
import 'package:image/image.dart' as img;
import 'main.dart' show AppLanguage, SmText;
import 'localization.dart';

/// Matches a centered viewport of the requested aspect ratio and its transform.
Uint8List cropPhoto(Uint8List bytes,
    {double zoom = 1,
    double panX = 0,
    double panY = 0,
    double aspectRatio = 1}) {
  final source = img.decodeImage(bytes);
  if (source == null) throw const FormatException('Fotoğraf açılamadı.');
  final oriented = img.bakeOrientation(source);
  final scale = zoom.clamp(1.0, 5.0);
  final baseWidth =
      math.min(oriented.width.toDouble(), oriented.height * aspectRatio);
  final baseHeight = baseWidth / aspectRatio;
  final width = (baseWidth / scale).round().clamp(1, oriented.width);
  final height = (baseHeight / scale).round().clamp(1, oriented.height);
  final x =
      ((oriented.width - baseWidth / scale) / 2 - panX * baseWidth / scale)
          .round()
          .clamp(0, oriented.width - width);
  final y =
      ((oriented.height - baseHeight / scale) / 2 - panY * baseHeight / scale)
          .round()
          .clamp(0, oriented.height - height);
  var result = img.copyCrop(oriented, x: x, y: y, width: width, height: height);
  if (result.width > 1600) result = img.copyResize(result, width: 1600);
  return Uint8List.fromList(img.encodeJpg(result, quality: 90));
}

Uint8List _cropInBackground(
        (Uint8List, double, double, double, double) request) =>
    cropPhoto(request.$1,
        zoom: request.$2,
        panX: request.$3,
        panY: request.$4,
        aspectRatio: request.$5);

class PhotoCropPage extends StatefulWidget {
  const PhotoCropPage({super.key, required this.bytes, required this.tr});
  final Uint8List bytes;
  final String Function(String) tr;
  @override
  State<PhotoCropPage> createState() => _PhotoCropPageState();
}

class _PhotoCropPageState extends State<PhotoCropPage> {
  final controller = TransformationController();
  Size viewport = const Size(1, 1);
  late final decoded = img.decodeImage(widget.bytes);
  late final oriented = decoded == null ? null : img.bakeOrientation(decoded!);
  double get aspect =>
      oriented == null ? 1 : oriented!.width / oriented!.height;
  bool saving = false;
  String tr(String value) {
    final language =
        context.dependOnInheritedWidgetOfExactType<AppLanguage>()?.language;
    return language == null ? widget.tr(value) : translate(value, language);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final matrix = controller.value;
      final zoom = matrix.getMaxScaleOnAxis();
      // InteractiveViewer scales from the upper-left; compensate its center.
      final result = await compute(_cropInBackground, (
        widget.bytes,
        zoom,
        matrix.storage[12] / viewport.width + (zoom - 1) / 2,
        matrix.storage[13] / viewport.height + (zoom - 1) / 2,
        aspect,
      ));
      if (mounted) Navigator.pop(context, result);
    } catch (_) {
      if (!mounted) return;
      setState(() => saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: SmText('Fotoğraf açılamadı.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(tr('Fotoğrafı düzenle'))),
        body: SafeArea(
            child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(children: [
                  Text(tr(
                      'Fotoğrafı kaydırıp yakınlaştırarak analiz edilecek kıyafetleri çerçeveye al.')),
                  const SizedBox(height: 12),
                  Expanded(child: LayoutBuilder(builder: (_, constraints) {
                    final width = math.min(
                        constraints.maxWidth, constraints.maxHeight * aspect);
                    viewport = Size(width, width / aspect);
                    return Center(
                        child: SizedBox.fromSize(
                            size: viewport,
                            child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: Stack(fit: StackFit.expand, children: [
                                  InteractiveViewer(
                                      key: const Key('crop-viewport'),
                                      transformationController: controller,
                                      alignment: Alignment.topLeft,
                                      minScale: 1,
                                      maxScale: 5,
                                      child: Image.memory(widget.bytes,
                                          width: viewport.width,
                                          height: viewport.height,
                                          fit: BoxFit.contain)),
                                  const IgnorePointer(
                                      child: DecoratedBox(
                                          decoration: BoxDecoration(
                                              border: Border.fromBorderSide(
                                                  BorderSide(
                                                      color: Color(0xFFD6B7F6),
                                                      width: 2))))),
                                ]))));
                  })),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                        child: OutlinedButton(
                      onPressed: saving ? null : () => Navigator.pop(context),
                      child: Text(tr('Vazgeç')),
                    )),
                    const SizedBox(width: 8),
                    Expanded(
                        child: FilledButton(
                      key: const Key('crop-confirm'),
                      onPressed: saving ? null : save,
                      child: Text(tr('Kırp ve devam et'),
                          textAlign: TextAlign.center),
                    )),
                  ]),
                  const SizedBox(height: 8),
                  Text(tr('Analizde yalnızca seçtiğin alan kullanılır.'),
                      textAlign: TextAlign.center),
                ]))),
      );
}
