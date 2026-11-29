import 'package:material_ui/material_ui.dart';
import 'closet.dart';
import 'localization.dart';
import 'main.dart' show currentLanguage, SmText, LocalStrings, photo;

class ProfileEditor extends StatefulWidget {
  const ProfileEditor(
      {super.key,
      required this.store,
      this.personal = false,
      this.combined = false,
      this.pickPhoto,
      this.profilePrefix = '',
      this.initialName,
      this.initialPhoto,
      this.savePersonal});

  /// When supplied, the shell owns authenticated upload and account guards.
  /// The callback must persist locally only after the server accepts the photo.
  final Future<void> Function(Map<String, String> values)? savePersonal;
  final String profilePrefix;
  final String? initialName, initialPhoto;
  final bool personal, combined;
  final Future<String?> Function()? pickPhoto;
  final ClosetStore store;
  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  final form = GlobalKey<FormState>();
  late final fields = {
    for (final key in [
      if (widget.personal) 'name',
      if (!widget.personal || widget.combined) ...['height', 'weight']
    ])
      key: TextEditingController(
          text: (key == 'name'
                  ? widget.initialName
                  : widget.store.profile[key]) ??
              '')
  };
  late String tone = widget.store.profile['tone'] ?? 'medium';
  late String shape = widget.store.profile['shape'] ?? 'straight';
  late String size = widget.store.profile['size'] ?? 'M';
  bool saving = false;
  late String? avatar = widget.initialPhoto;
  String tr(String s) =>
      translate(s, currentLanguage(context, fallback: widget.store.language));
  @override
  void dispose() {
    for (final controller in fields.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget field(String key, String label, {double? min, double? max}) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
          key: Key('profile-$key'),
          controller: fields[key],
          decoration: InputDecoration(labelText: tr(label), counterText: ''),
          keyboardType: min == null
              ? TextInputType.name
              : const TextInputType.numberWithOptions(decimal: true),
          maxLength: key == 'name' ? 80 : 6,
          errorBuilder: (_, message) => SmText(message),
          validator: (text) {
            if (min == null || text == null || text.isEmpty) return null;
            final value = double.tryParse(text.replaceAll(',', '.'));
            return value == null || value < min || value > max!
                ? '$min–$max'
                : null;
          }));
  Widget choice(String label, String value, Map<String, String> options,
          ValueChanged<String> onChanged) =>
      Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DropdownButtonFormField<String>(
              isExpanded: true,
              initialValue:
                  options.containsKey(value) ? value : options.keys.first,
              decoration: InputDecoration(labelText: tr(label)),
              items: [
                for (final x in options.entries)
                  DropdownMenuItem(value: x.key, child: SmText(x.value))
              ],
              onChanged: saving ? null : (x) => setState(() => onChanged(x!))));
  Future<void> pickAvatar() async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final image = await widget.pickPhoto?.call();
      if (mounted && image != null) setState(() => avatar = image);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: const SmText('Fotoğraf açılamadı.')));
      }
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Widget avatarButton() => SizedBox(
      key: const Key('profile-avatar'),
      width: 56,
      height: 56,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(
            child: Semantics(
                button: true,
                label: tr('Profil fotoğrafını değiştir'),
                child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: saving ? null : pickAvatar,
                    child: ClipOval(
                        child: avatar != null
                            ? photo(avatar!,
                                width: 56, height: 56, fit: BoxFit.cover)
                            : const ColoredBox(
                                color: Color(0xfffce4ec),
                                child:
                                    Icon(Icons.person_outline, size: 32)))))),
        Positioned(
            right: -4,
            bottom: -4,
            child: SizedBox(
                width: 32,
                height: 32,
                child: IconButton.filled(
                    key: const Key('profile-avatar-pencil'),
                    tooltip: tr('Profil fotoğrafını değiştir'),
                    padding: EdgeInsets.zero,
                    iconSize: 16,
                    onPressed: saving ? null : pickAvatar,
                    icon: const Icon(Icons.edit_outlined))))
      ]));

  @override
  Widget build(BuildContext context) => LocalStrings(
      language: widget.store.language,
      child: Scaffold(
        appBar: AppBar(
            title: SmText(widget.combined
                ? 'Stil Profilim ve Bilgilerim'
                : widget.personal
                    ? 'Bilgilerim'
                    : 'Stil Profilim')),
        body: SafeArea(
            child: Column(children: [
          Expanded(
              child: Form(
                  key: form,
                  child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                      children: [
                        if (widget.personal)
                          Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: avatarButton()),
                                const SizedBox(width: 16),
                                Expanded(child: field('name', 'Adın')),
                              ]),
                        if (!widget.personal || widget.combined) ...[
                          LayoutBuilder(builder: (context, constraints) {
                            final height =
                                field('height', 'Boy (cm)', min: 80, max: 250);
                            final weight =
                                field('weight', 'Kilo (kg)', min: 20, max: 350);
                            if (constraints.maxWidth < 340 ||
                                MediaQuery.textScalerOf(context).scale(16) >
                                    22) {
                              return Column(children: [height, weight]);
                            }
                            return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: height),
                                  const SizedBox(width: 16),
                                  Expanded(child: weight),
                                ]);
                          }),
                          choice(
                              'Ten rengi',
                              tone,
                              {
                                'light': 'Açık',
                                'medium': 'Orta',
                                'deep': 'Koyu'
                              },
                              (x) => tone = x),
                          choice(
                              'Vücut tipi',
                              shape,
                              {
                                'straight': 'Dikdörtgen',
                                'curved': 'Kum saati',
                                'pear': 'Armut',
                                'oval': 'Oval',
                                'triangle': 'Ters üçgen'
                              },
                              (x) => shape = x),
                          choice(
                              'Beden',
                              size,
                              {
                                for (final x in [
                                  'XS',
                                  'S',
                                  'M',
                                  'L',
                                  'XL',
                                  'XXL',
                                  '3XL',
                                  '4XL'
                                ])
                                  x: x
                              },
                              (x) => size = x),
                          const SmText(
                              'Bu profili kaydettiğinde hazır manken görünümün ten rengine, vücut tipine ve ölçülerine göre güncellenir.'),
                        ],
                      ]))),
          Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                      key: const Key('save-profile'),
                      onPressed: saving
                          ? null
                          : () async {
                              if (!form.currentState!.validate()) return;
                              setState(() => saving = true);
                              try {
                                final values = <String, String>{
                                  for (final x in fields.entries.where((x) =>
                                      widget.personal ? x.key == 'name' : true))
                                    (widget.personal
                                        ? '${widget.profilePrefix}${x.key}'
                                        : x.key): x.value.text.trim(),
                                  if (widget.personal && safeImage(avatar))
                                    '${widget.profilePrefix}photo': avatar!,
                                  if (!widget.personal) ...{
                                    'tone': tone,
                                    'shape': shape,
                                    'size': size
                                  }
                                };
                                if (widget.personal &&
                                    widget.savePersonal != null) {
                                  await widget.savePersonal!(values);
                                  if (widget.combined) {
                                    await widget.store.updateProfile({
                                      'height': fields['height']!.text.trim(),
                                      'weight': fields['weight']!.text.trim(),
                                      'tone': tone,
                                      'shape': shape,
                                      'size': size,
                                    });
                                  }
                                } else {
                                  await widget.store.updateProfile(values);
                                }
                                if (context.mounted) Navigator.pop(context);
                              } catch (_) {
                                if (mounted) {
                                  setState(() => saving = false);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                          content:
                                              const SmText('Kaydedilemedi.')));
                                }
                              }
                            },
                      icon: const Icon(Icons.check),
                      label: const SmText('Kaydet'))))
        ])),
      ));
}
