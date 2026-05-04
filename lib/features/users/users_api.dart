import '../../core/api_client.dart';
import '../auth/auth_user.dart';

class UsersApi {
  UsersApi(this._c);

  final ApiClient _c;

  Future<AuthUser> fetchMe() async {
    final raw = await _c.get('users/me');
    return AuthUser.fromJson(_asUserMap(raw));
  }

  Future<AuthUser> updateProfile({
    String? firstName,
    String? lastName,
  }) async {
    final body = <String, dynamic>{};
    if (firstName != null) body['firstName'] = firstName;
    if (lastName != null) body['lastName'] = lastName;
    final raw = await _c.post('users/me', body: body);
    return AuthUser.fromJson(_asUserMap(raw));
  }

  Map<String, dynamic> _asUserMap(dynamic raw) {
    if (raw is Map && raw['user'] is Map) {
      return Map<String, dynamic>.from(raw['user'] as Map);
    }
    return Map<String, dynamic>.from(raw as Map);
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _c.post(
      'users/me/password',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }
}
