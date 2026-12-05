import 'package:flutter/material.dart';
import '../main.dart';

class NightCard extends StatelessWidget {
  const NightCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: nightPanel,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: Colors.white.withOpacity(.07)),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(.2), blurRadius: 18, offset: const Offset(0, 8))],
    ),
    child: child,
  );
}

class NightButton extends StatelessWidget {
  const NightButton({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity, height: 52,
    child: FilledButton.icon(
      onPressed: onPressed, icon: Icon(icon ?? Icons.arrow_forward_rounded),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
      style: FilledButton.styleFrom(backgroundColor: nightRed, foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
    if (subtitle != null) ...[const SizedBox(height: 4), Text(subtitle!, style: const TextStyle(color: Colors.white54))],
  ]);
}
