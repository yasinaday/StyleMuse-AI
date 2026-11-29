import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'main.dart' show currentLanguage;
import 'localization.dart';

/// Reads Android PackageManager metadata through the platform plugin, independent
/// of account/session state. Never substitute a pubspec or debug build constant.
class InstalledVersionRow extends StatefulWidget {
  const InstalledVersionRow({super.key});
  @override
  State<InstalledVersionRow> createState() => _InstalledVersionRowState();
}

class _InstalledVersionRowState extends State<InstalledVersionRow> {
  String? version;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      if (info.version.trim().isNotEmpty &&
          info.buildNumber.trim().isNotEmpty) {
        setState(() => version = '${info.version} (${info.buildNumber})');
      }
    } catch (_) {
      // Metadata unavailable: show an explicit unknown value, never fake one.
    }
  }

  @override
  Widget build(BuildContext context) {
    final language = currentLanguage(context);
    return ListTile(
      key: const Key('installed-app-version'),
      leading: const Icon(Icons.info_outline, size: 21),
      title: Text('${translate('Uygulama sürümü', language)} · '
          '${version ?? translate('Bilinmiyor', language)}'),
    );
  }
}
