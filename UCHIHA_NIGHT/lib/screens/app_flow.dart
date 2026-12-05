import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_store.dart';
import '../ui/icons.dart';
import '../ui/logo.dart';
import '../ui/media_video.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'main_shell.dart';

class AppFlow extends StatefulWidget {
  const AppFlow({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<AppFlow> createState() => _AppFlowState();
}

class _AppFlowState extends State<AppFlow> {
  late final AuthStore store;
  int page = 0;

  @override
  void initState() {
    super.initState();
    store = AuthStore(widget.prefs);
    store.ensureDeveloper();
  }

  void go(int p) => setState(() => page = p);

  @override
  Widget build(BuildContext context) {
    final user = store.currentUser;
    if (user != null) {
      return MainShell(store: store, user: user, onLogout: () => go(1));
    }
    switch (page) {
      case 0:
        return SplashPage(onDone: () => go(1));
      case 1:
        return WelcomePage(onLogin: () => go(2), onBuy: () => go(3));
      case 2:
        return LoginPage(
          store: store,
          onSuccess: () => setState(() {}),
          onBack: () => go(1),
        );
      default:
        return BuyAccessPage(store: store, onBack: () => go(1));
    }
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: const [
        NightLogo(size: 96),
        SizedBox(height: 24),
        Text(
          'UCHIHA NIGHT',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 6),
        ),
        SizedBox(height: 8),
        Text(
          'Premium utility suite',
          style: TextStyle(color: NightColors.textDim, fontSize: 13, letterSpacing: 1.2),
        ),
      ],
    );
  }
}

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  bool _moved = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 5), _finish);
  }

  void _finish() {
    if (_moved || !mounted) return;
    _moved = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _finish,
        child: NightBackground(
          child: Stack(
            fit: StackFit.expand,
            children: [
              MediaVideo(
                asset: 'media/splash.mp4',
                loop: false,
                onEnded: _finish,
                fallback: const Center(child: _Brand()),
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xB3000000)],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 48,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0x66000000),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: NightColors.red.withAlpha(120)),
                    ),
                    child: const Text(
                      'Ketuk untuk masuk',
                      style: TextStyle(
                        color: NightColors.textDim,
                        fontSize: 12.5,
                        letterSpacing: 1,
                      ),
                    ),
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

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key, required this.onLogin, required this.onBuy});
  final VoidCallback onLogin;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: NightBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            children: [
              Row(
                children: const [
                  NightLogo(size: 38),
                  SizedBox(width: 12),
                  Text(
                    'UCHIHA NIGHT',
                    style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 3, fontSize: 14),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: NightColors.border),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF3A0B14), Color(0xFF0B0C11)],
                      ),
                    ),
                    child: MediaVideo(
                      asset: 'media/baner.mp4',
                      fallback: const Center(child: NightLogo(size: 84)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              const Text(
                'Selamat datang di\nUchiha Night',
                style: TextStyle(fontSize: 31, fontWeight: FontWeight.w800, height: 1.15),
              ),
              const SizedBox(height: 12),
              const Text(
                'Kumpulan tools premium dalam satu aplikasi yang rapi, cepat, dan aman digunakan.',
                style: TextStyle(color: NightColors.textDim, fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 32),
              PrimaryButton(label: 'Masuk', icon: NI.login, onPressed: onLogin),
              const SizedBox(height: 12),
              GhostButton(label: 'Beli akses', icon: NI.premium, onPressed: onBuy),
            ],
          ),
        ),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    required this.store,
    required this.onSuccess,
    required this.onBack,
  });
  final AuthStore store;
  final VoidCallback onSuccess;
  final VoidCallback onBack;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _user = TextEditingController();
  final TextEditingController _pass = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _user.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _busy = true);
    await Future<void>.delayed(const Duration(milliseconds: 500));
    final found = widget.store.login(_user.text.trim(), _pass.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (found == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Username atau password salah, atau akses belum disetujui.')),
      );
      return;
    }
    await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const LoadingPage()));
    if (!mounted) return;
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: '',
      onBack: widget.onBack,
      children: [
        const SizedBox(height: 12),
        const Center(child: NightLogo(size: 72)),
        const SizedBox(height: 22),
        const Center(
          child: Text('Masuk', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        ),
        const SizedBox(height: 6),
        const Center(
          child: Text(
            'Gunakan akun yang sudah disetujui developer.',
            style: TextStyle(color: NightColors.textDim),
          ),
        ),
        const SizedBox(height: 28),
        GlassCard(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              TextField(
                controller: _user,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  prefixIcon: Icon(NI.user),
                ),
              ),
              const SizedBox(height: 14),
              PasswordField(controller: _pass, label: 'Password'),
              const SizedBox(height: 22),
              PrimaryButton(
                label: 'Masuk',
                icon: NI.login,
                busy: _busy,
                onPressed: _login,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class LoadingPage extends StatefulWidget {
  const LoadingPage({super.key});

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage> {
  Timer? _timer;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 4), _close);
  }

  void _close() {
    if (_done || !mounted) return;
    _done = true;
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          const Center(child: _Brand()),
          Center(
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: MediaVideo(asset: 'media/loading.mp4', loop: false, fit: BoxFit.contain),
            ),
          ),
          Positioned(
            top: 48,
            right: 20,
            child: TextButton(
              onPressed: _close,
              child: const Text('Lewati', style: TextStyle(color: NightColors.textDim)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Plan {
  const _Plan(this.name, this.price, this.icon);
  final String name;
  final String price;
  final IconData icon;
}

class BuyAccessPage extends StatefulWidget {
  const BuyAccessPage({super.key, required this.store, required this.onBack});
  final AuthStore store;
  final VoidCallback onBack;

  @override
  State<BuyAccessPage> createState() => _BuyAccessPageState();
}

class _BuyAccessPageState extends State<BuyAccessPage> {
  static const List<_Plan> _plans = [
    _Plan('Member', '20.000', NI.user),
    _Plan('Reseller', '50.000', NI.sell),
    _Plan('VIP', '150.000', NI.premium),
    _Plan('Owner', '200.000', NI.key),
    _Plan('Developer', '500.000', NI.shield),
  ];

  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  String _role = 'Member';
  bool _busy = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _order() async {
    setState(() => _busy = true);
    final plan = _plans.firstWhere((p) => p.name == _role);
    final result = await widget.store.createOrder(
      _username.text,
      _password.text,
      plan.name,
      plan.price,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result)));
    if (result.startsWith('Order')) widget.onBack();
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: 'Beli akses',
      onBack: widget.onBack,
      children: [
        const SectionHeader(title: 'Pilih paket', subtitle: 'Akses aktif setelah disetujui developer.'),
        const SizedBox(height: 14),
        for (final plan in _plans)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GlassCard(
              highlight: _role == plan.name,
              onTap: () => setState(() => _role = plan.name),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  IconTile(icon: plan.icon, size: 42, filled: _role == plan.name),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(plan.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 2),
                        Text('Rp ${plan.price}', style: const TextStyle(color: NightColors.textDim)),
                      ],
                    ),
                  ),
                  if (_role == plan.name) const Icon(NI.check, color: NightColors.red),
                ],
              ),
            ),
          ),
        const SizedBox(height: 18),
        const SectionHeader(title: 'Data akun'),
        const SizedBox(height: 12),
        TextField(
          controller: _username,
          decoration: const InputDecoration(
            labelText: 'Username yang ingin didaftarkan',
            prefixIcon: Icon(NI.user),
          ),
        ),
        const SizedBox(height: 12),
        PasswordField(controller: _password, label: 'Password'),
        const SizedBox(height: 22),
        PrimaryButton(label: 'Kirim order', icon: NI.forward, busy: _busy, onPressed: _order),
      ],
    );
  }
}
