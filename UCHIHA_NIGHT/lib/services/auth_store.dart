import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/app_user.dart';

class AccessOrder {
  AccessOrder({required this.username, required this.password, required this.role,
    required this.price, this.status = 'PENDING', this.createdAt = ''});
  final String username, password, role, price;
  String status;
  final String createdAt;

  Map<String, dynamic> toJson() => {
    'username': username, 'password': password, 'role': role,
    'price': price, 'status': status, 'createdAt': createdAt,
  };
  factory AccessOrder.fromJson(Map<String, dynamic> j) => AccessOrder(
    username: j['username'] ?? '', password: j['password'] ?? '',
    role: j['role'] ?? 'Member', price: j['price'] ?? '',
    status: j['status'] ?? 'PENDING', createdAt: j['createdAt'] ?? '',
  );
}

class AuthStore {
  AuthStore(this.prefs);
  final SharedPreferences prefs;
  static const _usersKey = 'night_users_v1';
  static const _ordersKey = 'night_orders_v1';
  static const _currentKey = 'night_current_user';

  List<AppUser> get users {
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => AppUser.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) { return []; }
  }

  List<AccessOrder> get orders {
    final raw = prefs.getString(_ordersKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => AccessOrder.fromJson(Map<String, dynamic>.from(e))).toList();
    } catch (_) { return []; }
  }

  Future<void> _saveUsers(List<AppUser> value) async =>
      prefs.setString(_usersKey, jsonEncode(value.map((e) => e.toJson()).toList()));
  Future<void> _saveOrders(List<AccessOrder> value) async =>
      prefs.setString(_ordersKey, jsonEncode(value.map((e) => e.toJson()).toList()));

  bool get hasDeveloper => users.any((u) => u.username == 'padill');
  Future<void> ensureDeveloper() async {
    if (hasDeveloper) return;
    final list = users;
    list.add(const AppUser(username: 'padill', password: '102030',
      role: 'Developer', expired: 'Lifetime', approved: true));
    await _saveUsers(list);
  }

  AppUser? login(String username, String password) {
    final name = username.trim().toLowerCase();
    for (final u in users) {
      if (u.username.toLowerCase() == name && u.password == password && u.approved) {
        prefs.setString(_currentKey, u.username);
        return u;
      }
    }
    return null;
  }

  String? get currentUsername => prefs.getString(_currentKey);
  AppUser? get currentUser {
    final name = currentUsername;
    if (name == null) return null;
    for (final u in users) { if (u.username == name) return u; }
    return null;
  }

  Future<void> logout() async => prefs.remove(_currentKey);

  Future<String> createOrder(String username, String password, String role, String price) async {
    final name = username.trim();
    if (name.isEmpty || password.length < 4) return 'Username wajib diisi dan password minimal 4 karakter.';
    if (users.any((u) => u.username.toLowerCase() == name.toLowerCase()) ||
        orders.any((o) => o.username.toLowerCase() == name.toLowerCase())) {
      return 'Username sudah digunakan.';
    }
    final list = orders;
    list.add(AccessOrder(username: name, password: password, role: role,
      price: price, createdAt: DateTime.now().toIso8601String()));
    await _saveOrders(list);
    return 'Order berhasil dikirim ke developer.';
  }

  Future<void> decideOrder(String username, bool approve) async {
    final list = orders;
    final index = list.indexWhere((o) => o.username == username);
    if (index < 0) return;
    list[index].status = approve ? 'APPROVED' : 'REJECTED';
    await _saveOrders(list);
    if (approve) {
      final usersList = users;
      if (!usersList.any((u) => u.username.toLowerCase() == username.toLowerCase())) {
        final order = list[index];
        usersList.add(AppUser(username: order.username, password: order.password,
          role: order.role, expired: 'Menunggu pengaturan', approved: true));
        await _saveUsers(usersList);
      }
    }
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    final current = currentUser;
    if (current == null || current.password != oldPassword) {
      throw Exception('Password lama tidak sesuai.');
    }
    final list = users;
    final i = list.indexWhere((u) => u.username == current.username);
    if (i < 0) throw Exception('Akun tidak ditemukan.');
    list[i] = AppUser(username: current.username, password: newPassword,
      role: current.role, expired: current.expired, avatarPath: current.avatarPath,
      approved: current.approved);
    await _saveUsers(list);
  }

  Future<void> updateAvatar(String? path) async {
    final current = currentUser;
    if (current == null) return;
    final list = users;
    final i = list.indexWhere((u) => u.username == current.username);
    if (i < 0) return;
    list[i] = AppUser(username: current.username, password: current.password,
      role: current.role, expired: current.expired, avatarPath: path,
      approved: current.approved);
    await _saveUsers(list);
  }
}

