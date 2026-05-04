import '../../core/api_client.dart';
import 'auth_user.dart';

class AuthRepository {
  AuthRepository(this._client);

  final ApiClient _client;

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    await _client.post(
      'auth/register',
      body: {
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'password': password,
      },
    );
  }

  Future<({String accessToken, String refreshToken, AuthUser user})> login({
    required String email,
    required String password,
  }) async {
    final data = await _client.post(
      'auth/login',
      body: {'email': email, 'password': password},
    );

    if (data is! Map) {
      throw StateError('Invalid login response');
    }

    final map = Map<String, dynamic>.from(data);

    final accessToken = map['accessToken'] as String?;
    final refreshToken = map['refreshToken'] as String?;
    final userRaw = map['user'];

    if (accessToken == null || refreshToken == null || userRaw is! Map) {
      throw StateError('Invalid login response');
    }

    final user = AuthUser.fromJson(Map<String, dynamic>.from(userRaw));

    return (
      accessToken: accessToken,
      refreshToken: refreshToken,
      user: user,
    );
  }

  Future<String> refreshAccessToken({required String refreshToken}) async {
    final data = await _client.post(
      'auth/refresh',
      body: {'refreshToken': refreshToken},
    );
    final map = Map<String, dynamic>.from(data as Map);
    final t = map['accessToken'] as String?;
    if (t == null) throw StateError('Invalid refresh response');
    return t;
  }

  Future<void> logout({required String refreshToken}) async {
    await _client.post('auth/logout', body: {'refreshToken': refreshToken});
  }
}
