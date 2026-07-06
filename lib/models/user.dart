class User {
  final int id;
  final String username;
  final String? email;
  final String? avatarUrl;
  final String role;
  final String status;
  final DateTime? mutedUntil;
  final DateTime? lastLoginAt;
  final DateTime createdAt;

  User({
    required this.id, required this.username, this.email, this.avatarUrl,
    required this.role, required this.status, this.mutedUntil,
    this.lastLoginAt, required this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'], username: json['username'],
    email: json['email'], avatarUrl: json['avatar_url'],
    role: json['role'] ?? 'user', status: json['status'] ?? 'active',
    mutedUntil: json['muted_until'] != null ? DateTime.parse(json['muted_until']) : null,
    lastLoginAt: json['last_login_at'] != null ? DateTime.parse(json['last_login_at']) : null,
    createdAt: DateTime.parse(json['created_at']),
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'username': username, 'email': email, 'avatar_url': avatarUrl,
    'role': role, 'status': status,
  };
}
