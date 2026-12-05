import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/auth_store.dart';
import '../ui/icons.dart';
import '../ui/theme.dart';
import '../ui/widgets.dart';
import 'account_pages.dart';
import 'home_tab.dart';
import 'tools_tab.dart';

class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.store,
    required this.user,
    required this.onLogout,
  });
  final AuthStore store;
  final AppUser user;
  final VoidCallback onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  AppUser get _user => widget.store.currentUser ?? widget.user;

  Future<void> _logout() async {
    await widget.store.logout();
    if (!mounted) return;
    widget.onLogout();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      HomeTab(user: _user, onOpenTools: () => setState(() => _tab = 1)),
      const ToolsTab(),
      AccountTab(
        store: widget.store,
        user: _user,
        onChanged: () => setState(() {}),
        onLogout: _logout,
      ),
    ];
    return Scaffold(
      extendBody: true,
      body: NightBackground(
        child: SafeArea(
          bottom: false,
          child: IndexedStack(index: _tab, children: pages),
        ),
      ),
      bottomNavigationBar: _NightNavBar(
        index: _tab,
        onChanged: (int v) => setState(() => _tab = v),
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.label, this.icon);
  final String label;
  final IconData icon;
}

class _NightNavBar extends StatelessWidget {
  const _NightNavBar({required this.index, required this.onChanged});
  final int index;
  final ValueChanged<int> onChanged;

  static const List<_NavItem> _items = [
    _NavItem('Beranda', NI.home),
    _NavItem('Tools', NI.tools),
    _NavItem('Akun', NI.account),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        child: Container(
          height: 66,
          decoration: BoxDecoration(
            color: NightColors.surface.withAlpha(240),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: NightColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(150),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            children: [
              for (int i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavButton(
                    item: _items[i],
                    selected: i == index,
                    onTap: () => onChanged(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});
  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? NightColors.redSoft : NightColors.textFaint;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
            decoration: BoxDecoration(
              color: selected ? NightColors.red.withAlpha(36) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(item.icon, size: 24, color: color),
          ),
          const SizedBox(height: 3),
          Text(
            item.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
