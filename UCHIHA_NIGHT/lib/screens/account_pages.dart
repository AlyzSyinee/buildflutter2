import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/app_user.dart';
import '../services/auth_store.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';

class AccountTab extends StatefulWidget {
  const AccountTab({
    super.key,
    required this.store,
    required this.user,
    required this.onChanged,
    required this.onLogout,
  });
  final AuthStore store;
  final AppUser user;
  final VoidCallback onChanged;
  final VoidCallback onLogout;

  @override
  State<AccountTab> createState() => _AccountTabState();
}

class _AccountTabState extends State<AccountTab> {
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickAvatar() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (file == null) return;
    await widget.store.updateAvatar(file.path);
    if (!mounted) return;
    widget.onChanged();
  }

  Future<void> _openWhatsApp() async {
    bool ok = false;
    try {
      ok = await launchUrl(
        Uri.parse('https://wa.me/6285641810920'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      ok = false;
    }
    if (!ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka WhatsApp.')),
      );
    }
  }

  void _push(Widget page) {
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final AppUser user = widget.user;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
      children: [
        const Text('Akun', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(height: 18),
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              GestureDetector(
                onTap: _pickAvatar,
                child: Stack(
                  children: [
                    NightAvatar(name: user.username, path: user.avatarPath, radius: 36),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: NightColors.surfaceHigh,
                          shape: BoxShape.circle,
                          border: Border.all(color: NightColors.border),
                        ),
                        child: const Icon(NI.camera, size: 14, color: NightColors.redSoft),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    StatusPill(label: user.role, color: NightColors.redSoft, dot: false),
                    const SizedBox(height: 8),
                    Text(
                      'Aktif sampai: ${user.expired}',
                      style: const TextStyle(color: NightColors.textDim, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Keamanan'),
        const SizedBox(height: 12),
        GlassCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              MenuTile(
                icon: NI.lockReset,
                label: 'Ubah password',
                subtitle: 'Perbarui password akunmu',
                onTap: () => _push(ChangePasswordPage(store: widget.store)),
              ),
              if (user.role == 'Developer') ...[
                const Divider(height: 1, color: NightColors.border),
                MenuTile(
                  icon: NI.orders,
                  label: 'Order akses',
                  subtitle: 'Setujui atau tolak permintaan akses',
                  onTap: () => _push(OrdersPage(store: widget.store)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeader(title: 'Bantuan'),
        const SizedBox(height: 12),
        GlassCard(
          padding: EdgeInsets.zero,
          child: MenuTile(
            icon: NI.chat,
            label: 'WhatsApp',
            subtitle: '+62 856-4181-0920',
            onTap: _openWhatsApp,
          ),
        ),
        const SizedBox(height: 28),
        GhostButton(label: 'Keluar', icon: NI.logout, danger: true, onPressed: widget.onLogout),
      ],
    );
  }
}

class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key, required this.store});
  final AuthStore store;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final TextEditingController _old = TextEditingController();
  final TextEditingController _next = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _old.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (_next.text.length < 4 || _next.text != _confirm.text) {
      _toast('Password baru minimal 4 karakter dan konfirmasi harus sama.');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.store.changePassword(_old.text, _next.text);
      if (!mounted) return;
      _toast('Password berhasil diubah.');
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      _toast(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Ubah password',
      children: [
        const SectionHeader(
          title: 'Keamanan akun',
          subtitle: 'Gunakan password yang unik dan sulit ditebak.',
        ),
        const SizedBox(height: 18),
        PasswordField(controller: _old, label: 'Password lama'),
        const SizedBox(height: 12),
        PasswordField(controller: _next, label: 'Password baru'),
        const SizedBox(height: 12),
        PasswordField(controller: _confirm, label: 'Konfirmasi password baru'),
        const SizedBox(height: 24),
        PrimaryButton(label: 'Simpan password', icon: NI.check, busy: _busy, onPressed: _submit),
      ],
    );
  }
}

Color _statusColor(String status) {
  switch (status) {
    case 'APPROVED':
      return NightColors.success;
    case 'REJECTED':
      return NightColors.red;
    default:
      return NightColors.warning;
  }
}

String _statusLabel(String status) {
  switch (status) {
    case 'APPROVED':
      return 'Disetujui';
    case 'REJECTED':
      return 'Ditolak';
    default:
      return 'Menunggu';
  }
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key, required this.store});
  final AuthStore store;

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  @override
  Widget build(BuildContext context) {
    final List<AccessOrder> orders = widget.store.orders;
    return PageScaffold(
      title: 'Order akses',
      children: [
        if (orders.isEmpty)
          const GlassCard(
            padding: EdgeInsets.symmetric(vertical: 36, horizontal: 20),
            child: Column(
              children: [
                Icon(NI.orders, size: 36, color: NightColors.textFaint),
                SizedBox(height: 12),
                Text('Belum ada order.', style: TextStyle(color: NightColors.textDim)),
              ],
            ),
          ),
        for (final AccessOrder o in orders)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => OrderDetailPage(store: widget.store, username: o.username),
                ),
              ).then((_) {
                if (mounted) setState(() {});
              }),
              child: Row(
                children: [
                  const IconTile(icon: NI.user, size: 42),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.username, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 3),
                        Text(
                          '${o.role} \u00b7 Rp ${o.price}',
                          style: const TextStyle(color: NightColors.textDim, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  StatusPill(label: _statusLabel(o.status), color: _statusColor(o.status)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({super.key, required this.store, required this.username});
  final AuthStore store;
  final String username;

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  AccessOrder? _find() {
    for (final AccessOrder o in widget.store.orders) {
      if (o.username == widget.username) return o;
    }
    return null;
  }

  Future<void> _decide(String username, bool approve) async {
    await widget.store.decideOrder(username, approve);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final AccessOrder? o = _find();
    if (o == null) {
      return const PageScaffold(
        title: 'Detail order',
        children: [Text('Order tidak ditemukan.', style: TextStyle(color: NightColors.textDim))],
      );
    }
    return PageScaffold(
      title: 'Detail order',
      children: [
        GlassCard(
          child: Column(
            children: [
              InfoRow(icon: NI.user, label: 'Username', value: o.username),
              const Divider(height: 26, color: NightColors.border),
              InfoRow(icon: NI.badge, label: 'Role', value: o.role),
              const Divider(height: 26, color: NightColors.border),
              InfoRow(icon: NI.sell, label: 'Harga', value: 'Rp ${o.price}'),
              const Divider(height: 26, color: NightColors.border),
              Row(
                children: [
                  const IconTile(icon: NI.shield, size: 40),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Text('Status', style: TextStyle(color: NightColors.textDim)),
                  ),
                  StatusPill(label: _statusLabel(o.status), color: _statusColor(o.status)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (o.status == 'PENDING') ...[
          PrimaryButton(
            label: 'Setujui',
            icon: NI.check,
            onPressed: () => _decide(o.username, true),
          ),
          const SizedBox(height: 12),
          GhostButton(
            label: 'Tolak',
            icon: NI.close,
            danger: true,
            onPressed: () => _decide(o.username, false),
          ),
        ],
      ],
    );
  }
}
