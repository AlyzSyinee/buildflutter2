import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import '../services/api_service.dart';
import '../tools.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class ToolDetailPage extends StatelessWidget {
  const ToolDetailPage({super.key, required this.tool});
  final ToolDefinition tool;

  @override
  Widget build(BuildContext context) => tool.builder();
}

class ResultRow {
  const ResultRow(this.label, this.value);
  final String label;
  final String value;
}

String _s(Object? v) {
  if (v == null) return '-';
  final String t = v.toString();
  return t.isEmpty ? '-' : t;
}

abstract class BaseToolState<T extends StatefulWidget> extends State<T> {
  final ApiService api = ApiService();
  final TextEditingController input = TextEditingController();
  bool busy = false;
  String? error;
  List<ResultRow> rows = const [];
  Uint8List? preview;

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> run(Future<void> Function() task) async {
    if (input.text.trim().isEmpty) {
      setState(() => error = 'Masukkan data terlebih dahulu.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
      rows = const [];
      preview = null;
    });
    try {
      await task();
    } catch (e) {
      error = 'Gagal: ${e.toString().replaceFirst('Exception: ', '')}';
    }
    if (mounted) setState(() => busy = false);
  }

  Widget shell({
    required String title,
    required String hint,
    required IconData icon,
    required String description,
    required VoidCallback action,
  }) {
    return PageScaffold(
      title: title,
      children: [
        GlassCard(
          child: Row(
            children: [
              IconTile(icon: icon, size: 52, filled: true),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  description,
                  style: const TextStyle(color: NightColors.textDim, height: 1.4),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: input,
          enabled: !busy,
          decoration: InputDecoration(labelText: hint),
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: busy ? 'Memproses' : 'Proses',
          icon: NI.bolt,
          busy: busy,
          onPressed: action,
        ),
        if (error != null) ...[
          const SizedBox(height: 18),
          _ErrorCard(message: error!),
        ],
        if (preview != null) ...[
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              color: NightColors.surface,
              child: Image.memory(
                preview!,
                fit: BoxFit.contain,
                errorBuilder: (context, err, stack) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Pratinjau tidak tersedia.', style: TextStyle(color: NightColors.textDim)),
                ),
              ),
            ),
          ),
        ],
        if (rows.isNotEmpty) ...[
          const SizedBox(height: 18),
          _ResultCard(rows: rows),
        ],
      ],
    );
  }

  Future<String> saveBytes(Uint8List bytes, String name) async {
    final Directory root =
        await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
    final Directory dir = Directory('${root.path}/UCHIHA_NIGHT');
    await dir.create(recursive: true);
    final File file = File('${dir.path}/$name');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: NightColors.red.withAlpha(24),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: NightColors.red.withAlpha(90)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(NI.error, color: NightColors.redSoft, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.rows});
  final List<ResultRow> rows;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Hasil', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
              ),
              IconButton(
                tooltip: 'Salin semua',
                icon: const Icon(NI.copy, size: 20),
                onPressed: () {
                  final String all = rows.map((r) => '${r.label}: ${r.value}').join('\n');
                  Clipboard.setData(ClipboardData(text: all));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Hasil disalin.')),
                  );
                },
              ),
            ],
          ),
          for (int i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 22, color: NightColors.border),
            Text(
              rows[i].label,
              style: const TextStyle(color: NightColors.textDim, fontSize: 12.5),
            ),
            const SizedBox(height: 3),
            SelectableText(
              rows[i].value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ],
        ],
      ),
    );
  }
}

class FfToolPage extends StatefulWidget {
  const FfToolPage({super.key});

  @override
  State<FfToolPage> createState() => _FfToolPageState();
}

class _FfToolPageState extends BaseToolState<FfToolPage> {
  @override
  Widget build(BuildContext context) => shell(
        title: 'FF Stalk',
        hint: 'UID Free Fire',
        icon: NI.game,
        description: 'Lihat detail profil akun Free Fire berdasarkan UID.',
        action: () => run(() async {
          final j = await api.ffStalk(input.text.trim());
          final p = j['profile'] as Map<String, dynamic>? ?? {};
          final ranks = p['ranks'] as Map<String, dynamic>? ?? {};
          final br = ranks['br'] as Map<String, dynamic>? ?? {};
          final cs = ranks['cs'] as Map<String, dynamic>? ?? {};
          rows = [
            ResultRow('Nickname', _s(p['nickname'])),
            ResultRow('UID', _s(p['uid'])),
            ResultRow('Level', _s(p['level'])),
            ResultRow('Region', _s(p['region'])),
            ResultRow('Server', _s(p['server'])),
            ResultRow('Likes', _s(p['likesText'] ?? p['likes'])),
            ResultRow('Prime', _s(p['prime']?['level'])),
            ResultRow('BR points', _s(br['pointsText'] ?? br['points'])),
            ResultRow('CS tier', _s(cs['tier'])),
            ResultRow('Booyah pass', _s(p['booyahPass']?['text'])),
            ResultRow('Clan', _s(p['clan']?['name'])),
            ResultRow('Usia akun', _s(p['dates']?['accountAgeText'])),
            ResultRow('Estimasi', _s(p['estimate']?['text'])),
          ];
        }),
      );
}

class TikTokToolPage extends StatefulWidget {
  const TikTokToolPage({super.key});

  @override
  State<TikTokToolPage> createState() => _TikTokToolPageState();
}

class _TikTokToolPageState extends BaseToolState<TikTokToolPage> {
  @override
  Widget build(BuildContext context) => shell(
        title: 'TikTok Stalk',
        hint: 'Username TikTok tanpa @',
        icon: NI.userSearch,
        description: 'Cek profil publik TikTok berdasarkan username.',
        action: () => run(() async {
          final j = await api.tiktokStalk(input.text.trim());
          final d = j['data'] as Map<String, dynamic>? ?? {};
          rows = [
            ResultRow('Username', _s(d['username'])),
            ResultRow('Nama', _s(d['name'])),
            ResultRow('Followers', _s(d['followers'])),
            ResultRow('Following', _s(d['following'])),
            ResultRow('Likes', _s(d['likes'])),
            ResultRow('Posts', _s(d['posts'])),
            ResultRow('Verified', _s(d['verified'])),
            ResultRow('Private', _s(d['private'])),
            ResultRow('Bio', _s(d['bio'])),
          ];
        }),
      );
}

class WinkToolPage extends StatefulWidget {
  const WinkToolPage({super.key});

  @override
  State<WinkToolPage> createState() => _WinkToolPageState();
}

class _WinkToolPageState extends BaseToolState<WinkToolPage> {
  @override
  Widget build(BuildContext context) => shell(
        title: 'Wink',
        hint: 'URL gambar publik',
        icon: NI.sparkle,
        description: 'Pertajam dan perjelas kualitas gambar dengan Wink.',
        action: () => run(() async {
          final j = await api.wink(input.text.trim());
          rows = [
            ResultRow('Status', _s(j['status'])),
            ResultRow('URL hasil', _s(j['resultUrl'] ?? j['result'])),
          ];
        }),
      );
}

class RemoveBgToolPage extends StatefulWidget {
  const RemoveBgToolPage({super.key});

  @override
  State<RemoveBgToolPage> createState() => _RemoveBgToolPageState();
}

class _RemoveBgToolPageState extends BaseToolState<RemoveBgToolPage> {
  @override
  Widget build(BuildContext context) => shell(
        title: 'Remove BG',
        hint: 'URL gambar publik',
        icon: NI.removeBg,
        description: 'Hapus latar belakang gambar secara otomatis.',
        action: () => run(() async {
          final bytes = await api.removeBackground(input.text.trim());
          final path = await saveBytes(
            bytes,
            'removed_${DateTime.now().millisecondsSinceEpoch}.png',
          );
          preview = bytes;
          rows = [ResultRow('Disimpan di', path)];
        }),
      );
}

class MediaFireToolPage extends StatefulWidget {
  const MediaFireToolPage({super.key});

  @override
  State<MediaFireToolPage> createState() => _MediaFireToolPageState();
}

class _MediaFireToolPageState extends BaseToolState<MediaFireToolPage> {
  @override
  Widget build(BuildContext context) => shell(
        title: 'MediaFire',
        hint: 'Tempel link MediaFire',
        icon: NI.cloud,
        description: 'Periksa detail file dari tautan MediaFire.',
        action: () => run(() async {
          final j = await api.mediaFire(input.text.trim());
          final r = j['result'] as Map<String, dynamic>? ?? {};
          rows = [
            ResultRow('Nama', _s(r['filename'])),
            ResultRow('Format', _s(r['extension'])),
            ResultRow('Ukuran', _s(r['filesize'])),
            ResultRow('Upload', _s(r['uploaded'])),
            ResultRow('URL download', _s(r['download_url'])),
          ];
        }),
      );
}
