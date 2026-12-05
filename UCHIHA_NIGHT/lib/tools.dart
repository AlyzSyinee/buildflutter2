import 'package:flutter/material.dart';
import 'screens/tool_pages.dart';
import 'ui/icons.dart';

class ToolDefinition {
  const ToolDefinition(this.name, this.icon, this.description, this.builder);
  final String name;
  final String description;
  final IconData icon;
  final Widget Function() builder;
}

// Tambah / hapus tools di sini. Halaman tiap tool ada di screens/tool_pages.dart.
final List<ToolDefinition> tools = [
  ToolDefinition('Wink', NI.sparkle, 'Pertajam dan perjelas kualitas gambar.', () => const WinkToolPage()),
  ToolDefinition('TikTok Stalk', NI.userSearch, 'Cek profil publik TikTok.', () => const TikTokToolPage()),
  ToolDefinition('FF Stalk', NI.game, 'Cek profil akun Free Fire.', () => const FfToolPage()),
  ToolDefinition('Remove BG', NI.removeBg, 'Hapus latar belakang gambar.', () => const RemoveBgToolPage()),
  ToolDefinition('MediaFire', NI.cloud, 'Periksa tautan MediaFire.', () => const MediaFireToolPage()),
];
