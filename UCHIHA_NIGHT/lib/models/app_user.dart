class AppUser {
  const AppUser({
    required this.username,
    required this.password,
    required this.role,
    required this.expired,
    this.avatarPath,
    this.approved = true,
  });

  final String username;
  final String password;
  final String role;
  final String expired;
  final String? avatarPath;
  final bool approved;

  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
    'role': role,
    'expired': expired,
    'avatarPath': avatarPath,
    'approved': approved,
  };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    username: json['username'] as String? ?? '',
    password: json['password'] as String? ?? '',
    role: json['role'] as String? ?? 'Member',
    expired: json['expired'] as String? ?? 'Belum ditentukan',
    avatarPath: json['avatarPath'] as String?,
    approved: json['approved'] as bool? ?? false,
  );
}
