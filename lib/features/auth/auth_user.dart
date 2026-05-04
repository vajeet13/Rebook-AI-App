/// Current user snapshot (JWT subject / profile fields from API).
class AuthUser {
  AuthUser({
    required this.id,
    required this.email,
    required this.role,
    this.firstName,
    this.lastName,
  });

  final String id;
  final String email;
  final String role;
  final String? firstName;
  final String? lastName;

  bool get isAdmin => role.toLowerCase() == 'admin';

  String get displayName {
    final f = firstName ?? '';
    final l = lastName ?? '';
    final combined = '$f $l'.trim();
    if (combined.isNotEmpty) return combined;
    return email;
  }

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: (json['role'] ?? 'user').toString(),
      firstName: json['firstName']?.toString(),
      lastName: json['lastName']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'role': role,
        if (firstName != null) 'firstName': firstName,
        if (lastName != null) 'lastName': lastName,
      };
}
