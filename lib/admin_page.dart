import 'main.dart' show SmText, currentLanguage;
import 'localization.dart';
import 'dart:convert';
import 'dart:math';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'admin_api.dart';
import 'stylemuse_api.dart';

/// Native private diagnostics. Route visibility is not an authorization boundary.
class AdminPage extends StatefulWidget {
  const AdminPage(
      {super.key, required this.api, this.importProducts, this.openUrl});
  final AdminApi api;
  final Future<bool> Function(Uri)? openUrl;
  final Future<void> Function()? importProducts;
  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  Map<String, dynamic>? _data;
  bool _busy = false;
  bool _balanceBusy = false;
  final _scroll = ScrollController();
  final Map<String, bool> _expanded = {};
  bool _denied = false;
  String _status = '';
  String? _tokenRequest;
  String? _falBalance, _replicateBalance;
  Future<void> _openBilling(String url) async {
    if (_denied) return;
    final uri = Uri.parse(url);
    try {
      if (await (widget.openUrl?.call(uri) ??
          launchUrl(uri, mode: LaunchMode.externalApplication))) return;
    } on PlatformException {
      // No usable browser.
    }
    if (!mounted || _denied) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: SmText('Bakiye sayfası tarayıcıda açılamadı.')));
  }

  String tr(String s) => translate(s, currentLanguage(context));
  String balanceLine(String label, Object? amount) =>
      '$label · ${amount ?? 'Bilinmiyor'}${amount == null ? '' : ' USD'}';
  final _amount = TextEditingController();
  final _code = TextEditingController();
  final _credit = TextEditingController();
  static const _encoder = JsonEncoder.withIndent('  ');
  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _scroll.dispose();
    _amount.dispose();
    _code.dispose();
    _credit.dispose();
    super.dispose();
  }

  Future<void> _perform(Future<void> Function() operation) async {
    if (_busy || _denied) return;
    setState(() {
      _busy = true;
      _status = '';
    });
    try {
      await operation();
    } on StyleMuseApiException catch (error) {
      if (!mounted) return;
      setState(() {
        if (error.status == 401 ||
            error.status == 403 ||
            error.code == 'session_changed') {
          _data = null;
          _falBalance = null;
          _replicateBalance = null;
          _denied = true;
          _tokenRequest = null;
          _code.clear();
        }
        _status = 'İşlem tamamlanamadı. (${error.code})';
      });
    } catch (_) {
      if (mounted)
        setState(() {
          _status =
              'İşlem tamamlanamadı. Yeniden göndermeden önce durumu kontrol edin.';
        });
    } finally {
      if (mounted)
        setState(() {
          _busy = false;
        });
    }
  }

  Future<void> _refresh() => _perform(() async {
        final result = await widget.api.overview();
        if (mounted)
          setState(() {
            _data = result;
          });
      });
  Future<void> _requestTokens() => _perform(() async {
        final amount = int.tryParse(_amount.text);
        if (amount == null || amount < 1 || amount > 10000) {
          setState(() {
            _status = '1–10000 arasında tam sayı girin.';
          });
          return;
        }
        final result = await widget.api.requestTokens(amount);
        if (!mounted) return;
        setState(() {
          _tokenRequest = result['request_id'] as String?;
          _code.clear();
          _status =
              'Doğrulama kodu yönetici e-postasına gönderildi. Kod 5 dakika geçerlidir.';
        });
      });
  Future<void> _confirmTokens() => _perform(() async {
        if (_tokenRequest == null || !RegExp(r'^\d{6}$').hasMatch(_code.text)) {
          setState(() {
            _status = '6 haneli kod girin.';
          });
          return;
        }
        final result =
            await widget.api.confirmTokens(_tokenRequest!, _code.text);
        if (!mounted) return;
        setState(() {
          _tokenRequest = null;
          _code.clear();
          _status = 'Jeton bakiyesi: ${result['balance']}';
        });
        final fresh = await widget.api.overview();
        if (mounted)
          setState(() {
            _data = fresh;
          });
      });
  static String _uuid() {
    final r = Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 15) | 64;
    b[8] = (b[8] & 63) | 128;
    final s = b.map((v) => v.toRadixString(16).padLeft(2, '0')).join();
    return '${s.substring(0, 8)}-${s.substring(8, 12)}-${s.substring(12, 16)}-${s.substring(16, 20)}-${s.substring(20)}';
  }

  Future<void> _loadBalances() async {
    if (_balanceBusy || _denied) return;
    setState(() => _balanceBusy = true);
    try {
      await _perform(() async {
        await Future.wait([true, false].map((isFal) async {
          try {
            final result = await (isFal
                ? widget.api.falCredit()
                : widget.api.replicateCredit());
            if (!mounted || _denied) return;
            setState(() {
              if (isFal) {
                _falBalance = balanceLine('fal.ai', result['available_usd']);
              } else {
                _replicateBalance = balanceLine(
                    'Replicate (son manuel kayıt)', result['available_usd']);
              }
            });
          } on StyleMuseApiException catch (error) {
            if (error.status == 401 ||
                error.status == 403 ||
                error.code == 'session_changed') rethrow;
            if (!mounted || _denied) return;
            setState(() {
              final message = '${isFal ? 'fal.ai' : 'Replicate'} · '
                  'Bakiye alınamadı: ${error.code}';
              if (isFal) {
                _falBalance = message;
              } else {
                _replicateBalance = message;
              }
            });
          } catch (_) {
            if (!mounted || _denied) return;
            setState(() {
              final message =
                  '${isFal ? 'fal.ai' : 'Replicate'} · Bakiye alınamadı';
              if (isFal) {
                _falBalance = message;
              } else {
                _replicateBalance = message;
              }
            });
          }
        }));
      });
    } finally {
      if (mounted) setState(() => _balanceBusy = false);
    }
  }

  Widget _section(String title, List<Widget> children) => Card(
      key: ValueKey('admin-section-$title'),
      child: ExpansionTile(
          key: ValueKey('admin-expansion-$title'),
          onExpansionChanged: (expanded) {
            _expanded[title] = expanded;
            if (expanded && title == 'Sağlayıcı bakiye takibi') _loadBalances();
          },
          initiallyExpanded: _expanded[title] ?? false,
          title: SmText(title, style: Theme.of(context).textTheme.titleMedium),
          childrenPadding: const EdgeInsets.all(16),
          children: children));
  Widget _rows(String title, String key, {bool? incomplete}) {
    final raw = _data?[key];
    final rows = raw is List
        ? raw
            .where((row) =>
                incomplete == null ||
                (row is Map &&
                        !['done', 'complete', 'completed', 'succeeded']
                            .contains(row['state'])) ==
                    incomplete)
            .toList()
        : [];
    return _section(title, [
      if (rows.isEmpty)
        const SmText('Henüz kayıt yok.')
      else
        ...rows.map<Widget>((row) => ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: SmText(row is Map
                ? '${row['id'] ?? row['job'] ?? row['owner'] ?? ''} · ${row['state'] ?? row['outcome'] ?? ''}'
                : 'Kayıt'),
            children: [SelectableText(_encoder.convert(row))]))
    ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: const SmText('Yönetici ayarları ve bildirimler'),
            actions: [
              IconButton(
                  onPressed: _busy || _denied ? null : _refresh,
                  icon: const Icon(Icons.refresh),
                  tooltip: tr('Durumu yenile'))
            ]),
        body: SafeArea(
            child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                children: [
              SizedBox(
                  height: 4,
                  child: _busy ? const LinearProgressIndicator() : null),
              if (_status.isNotEmpty)
                Semantics(
                    liveRegion: true,
                    child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: SmText(_status))),
              if (_denied)
                const SmText(
                    'Bu sayfa için doğrulanmış yönetici oturumu gerekir. Çıkıp doğru hesapla yeniden giriş yapın.'),
              if (!_denied && _data != null) ...[
                const SmText(
                    'Son 50 iş ve sınırlı işlem geçmişi. Maskeler ve kategoriler anlamsal olarak doğrulanmış değildir. Yenileme ücretli çıkarım başlatmaz.'),
                _rows('Başarısız ve yarım kalan işler', 'jobs',
                    incomplete: true),
                _rows('Hatalar ve bildirimler', 'errors'),
                _rows('Analiz geçmişi ve iş ayrıntıları', 'jobs',
                    incomplete: false),
                OutlinedButton.icon(
                    onPressed: _busy
                        ? null
                        : () => _perform(() async {
                              await Clipboard.setData(
                                  ClipboardData(text: _encoder.convert(_data)));
                              if (mounted)
                                setState(() {
                                  _status = 'Güvenli rapor kopyalandı.';
                                });
                            }),
                    icon: const Icon(Icons.copy),
                    label: const SmText('Raporu kopyala')),
                _rows('Parça kimliği, maske ve sağlayıcı eşleşmesi',
                    'enhancement_audit'),
                _rows('İşlem maliyet defteri', 'operations'),
                _rows('Jeton bakiyeleri', 'token_balances'),
                _rows('Jeton yükleme geçmişi', 'token_load_history'),
                _section('Jeton Yükle', [
                  TextField(
                      controller: _amount,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                          labelText: tr('Jeton adedi (1–10000)')),
                      enabled: !_busy),
                  FilledButton(
                      onPressed: _busy ? null : _requestTokens,
                      child: const SmText('E-posta kodu gönder')),
                  if (_tokenRequest != null) ...[
                    TextField(
                        controller: _code,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        decoration: InputDecoration(
                            labelText: tr('6 haneli doğrulama kodu')),
                        enabled: !_busy),
                    FilledButton(
                        onPressed: _busy ? null : _confirmTokens,
                        child: const SmText('Jetonları yükle')),
                  ],
                  const SmText(
                      'Satın alma değildir. Yalnızca mevcut e-posta onaylı yönetici yükleme akışı.'),
                ]),
                _section('Sağlayıcı bakiye takibi', [
                  SizedBox(
                      height: 4,
                      child: _balanceBusy
                          ? const LinearProgressIndicator(
                              key: Key('provider-loading'))
                          : null),
                  OutlinedButton.icon(
                      onPressed: () =>
                          _openBilling('https://replicate.com/account/billing'),
                      icon: const Icon(Icons.open_in_new),
                      label: const SmText('Replicate bakiyem')),
                  OutlinedButton.icon(
                      onPressed: () =>
                          _openBilling('https://fal.ai/dashboard/billing'),
                      icon: const Icon(Icons.open_in_new),
                      label: const SmText('fal.ai bakiyem')),
                  SmText(_falBalance ?? 'fal.ai · Henüz sorgulanmadı'),
                  SmText(_replicateBalance ??
                      'Replicate · Son manuel kayıt sorgulanmadı'),
                  const SmText(
                      'Replicate kaydı 24 saatlik yönetici notudur; çıkarım izni veya gerçek ödeme değildir.'),
                  TextField(
                      controller: _credit,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                          labelText: tr('Replicate kalan kredi (USD)')),
                      enabled: !_busy),
                  OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () => _perform(() async {
                                final text = _credit.text.trim();
                                if (!RegExp(r'^(?:[0-9]{1,5}|100000)(?:\.[0-9]{1,2})?$')
                                        .hasMatch(text) ||
                                    (double.tryParse(text) ?? -1) > 100000) {
                                  setState(() {
                                    _status =
                                        'Geçerli USD tutarı girin (0–100000).';
                                  });
                                  return;
                                }
                                final result = await widget.api
                                    .recordReplicateCredit(text, _uuid());
                                if (mounted)
                                  setState(() {
                                    _replicateBalance = balanceLine(
                                        'Replicate (son manuel kayıt)',
                                        result['available_usd']);
                                  });
                              }),
                      child: const SmText('Replicate notunu kaydet')),
                  OutlinedButton(
                      onPressed: _busy ? null : _loadBalances,
                      child: const SmText('Son Replicate kaydını getir')),
                  OutlinedButton(
                      onPressed: _busy ? null : _loadBalances,
                      child: const SmText('fal.ai bakiyesini sorgula')),
                ]),
                _section('Toplu ürün aktarımı', [
                  const SmText(
                      'Mevcut dolap korunur. StyleMuse ürün paketini içe aktarın.'),
                  OutlinedButton(
                      onPressed: _busy || widget.importProducts == null
                          ? null
                          : () => _perform(widget.importProducts!),
                      child: const SmText('Ürün paketini içe aktar')),
                  if (widget.importProducts == null)
                    const SmText(
                        'Ürün paketi seçicisi bu kurulumda bağlı değil.'),
                ]),
                _section('Bağlantı durumu ve güvenli ayarlar', [
                  SelectableText(_encoder.convert(_data!['settings'])),
                  const SmText(
                      'Gizli anahtarlar, oturum çerezleri, doğrulama kodları ve kaynak fotoğraflar rapora dahil edilmez. Android yetkilendirmesi mevcut Google hesabını kullanır.'),
                  OutlinedButton(
                      onPressed: _busy ? null : _refresh,
                      child: const SmText('Yeniden kontrol et')),
                ]),
              ],
            ])),
      );
}
