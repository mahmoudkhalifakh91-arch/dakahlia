enum UserRole {
  manager('manager', 'مدير'),
  security('security', 'أمن البوابة'),
  warehouse('warehouse', 'المخازن');

  final String key;
  final String label;
  const UserRole(this.key, this.label);

  static UserRole fromKey(String key) {
    return UserRole.values.firstWhere(
      (r) => r.key == key,
      orElse: () => UserRole.security,
    );
  }
}

class AppUser {
  final String id;
  final String name;
  final String username;
  final String password;
  final UserRole role;
  final bool isActive;
  final String phone;
  final DateTime createdAt;

  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    this.password = '',
    required this.role,
    this.isActive = true,
    this.phone = '',
    required this.createdAt,
  });

  AppUser copyWith({
    String? id,
    String? name,
    String? username,
    String? password,
    UserRole? role,
    bool? isActive,
    String? phone,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      password: password ?? this.password,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'username': username,
        'role': role.key,
        'isActive': isActive,
        'phone': phone,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        username: json['username'] as String? ?? '',
        password: json['password'] as String? ?? '',
        role: UserRole.fromKey(json['role'] as String? ?? 'security'),
        isActive: json['isActive'] as bool? ?? true,
        phone: json['phone'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );

  static List<AppUser> defaultUsers() => [
        AppUser(
          id: 'u_manager',
          name: 'أحمد محمود (مدير النظام)',
          username: 'admin',
          password: '123456',
          role: UserRole.manager,
          phone: '01000000001',
          createdAt: DateTime(2026, 1, 1),
        ),
        AppUser(
          id: 'u_security',
          name: 'محمد السيد (أمن البوابة)',
          username: 'security',
          password: '123',
          role: UserRole.security,
          phone: '01000000002',
          createdAt: DateTime(2026, 1, 1),
        ),
        AppUser(
          id: 'u_warehouse',
          name: 'إبراهيم علي (أمين المخزن)',
          username: 'warehouse',
          password: '123',
          role: UserRole.warehouse,
          phone: '01000000003',
          createdAt: DateTime(2026, 1, 1),
        ),
      ];
}
