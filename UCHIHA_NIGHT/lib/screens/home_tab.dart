import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../tools.dart';
import '../ui/icons.dart';
import '../ui/logo.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'tool_pages.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key, required this.user, required this.onOpenTools});
  final AppUser user;
  final VoidCallback onOpenTools;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final TextEditingController _search = TextEditingController();
  bool _online = true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _spotifyHint() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Spotify belum dikonfigurasi. Tambahkan OAuth dan endpoint backend sesuai README.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppUser user = widget.user;
    final Color statusColor = _online ? NightColors.success : NightColors.red;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
      children: [
        Row(
          children: [
            NightAvatar(name: user.username, path: user.avatarPath, radius: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Selamat datang',
                    style: TextStyle(color: NightColors.textDim, fontSize: 12.5),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => setState(() => _online = !_online),
              child: StatusPill(label: _online ? 'Online' : 'Offline', color: statusColor),
            ),
          ],
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onSubmitted: (_) => _spotifyHint(),
          decoration: InputDecoration(
            hintText: 'Cari lagu di Spotify',
            prefixIcon: const Icon(NI.search),
            suffixIcon: IconButton(icon: const Icon(NI.forward), onPressed: _spotifyHint),
          ),
        ),
        const SizedBox(height: 18),
        const _BrandBanner(),
        const SizedBox(height: 26),
        const SectionHeader(title: 'Akses cepat'),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final ToolDefinition t in tools.take(4)) Expanded(child: _QuickTool(tool: t)),
          ],
        ),
        const SizedBox(height: 26),
        const SectionHeader(title: 'Akun'),
        const SizedBox(height: 12),
        GlassCard(
          child: Column(
            children: [
              InfoRow(icon: NI.badge, label: 'Role', value: user.role),
              const Divider(height: 26, color: NightColors.border),
              InfoRow(icon: NI.event, label: 'Masa aktif', value: user.expired),
            ],
          ),
        ),
        const SizedBox(height: 26),
        const SectionHeader(title: 'Berita Free Fire'),
        const SizedBox(height: 12),
        SizedBox(
          height: 138,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: const [
              _NewsCard(title: 'Update Free Fire', subtitle: 'Tambahkan konten berita terbaru di sini.'),
              _NewsCard(title: 'Event terbaru', subtitle: 'Geser untuk melihat berita lainnya.'),
              _NewsCard(title: 'Uchiha Night', subtitle: 'Informasi dan pengumuman.'),
            ],
          ),
        ),
        const SizedBox(height: 28),
        const Center(
          child: Text(
            'Project by Dilzz',
            style: TextStyle(color: NightColors.textFaint, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _BrandBanner extends StatelessWidget {
  const _BrandBanner();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: NightColors.border),
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3A0B14), Color(0xFF0B0C11)],
            ),
          ),
          child: Stack(
            children: [
              const Positioned(right: -22, top: -22, child: NightLogo(size: 170)),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: const [
                      StatusPill(label: 'Premium', color: NightColors.redSoft),
                      SizedBox(height: 10),
                      Text(
                        'Uchiha Night',
                        style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: .4),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Tools premium dalam satu tempat',
                        style: TextStyle(color: NightColors.textDim, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickTool extends StatelessWidget {
  const _QuickTool({required this.tool});
  final ToolDefinition tool;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => ToolDetailPage(tool: tool)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          children: [
            IconTile(icon: tool.icon, size: 54),
            const SizedBox(height: 8),
            Text(
              tool.name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  const _NewsCard({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: NightColors.border),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3A0B14), Color(0xFF12131A)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(NI.news, color: NightColors.redSoft, size: 22),
          const Spacer(),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 4),
          Text(
            subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: NightColors.textDim, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
