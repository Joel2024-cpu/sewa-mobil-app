class UserModel {
  final String? id;
  final String name;
  final String email;
  final String? phone;
  final String role;
  final bool isActive;

  UserModel({
    this.id,
    required this.name,
    required this.email,
    this.phone,
    this.role = 'user',
    this.isActive = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['_id'] as String?,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      role: json['role'] as String? ?? 'user',
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
    };
  }

  bool get isAdmin => role == 'admin';
}