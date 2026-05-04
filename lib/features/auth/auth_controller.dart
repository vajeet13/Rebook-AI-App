import 'package:flutter/foundation.dart';

import '../../core/api_client.dart';
import '../../core/storage_service.dart';
import '../users/users_api.dart';
import 'auth_repository.dart';
import 'auth_user.dart';

/// Holds session + notifies GoRouter (`refreshListenable`) and widgets.
class AuthController extends ChangeNotifier {
  AuthController(this._storage) {
    _client = ApiClient(
      accessTokenGetter: () => _accessToken,
    );
    _client.onUnauthorized = _handleUnauthorized;
    _repo = AuthRepository(_client);
    _usersApi = UsersApi(_client);
  }

  final StorageService _storage;
  late final ApiClient _client;
  late final AuthRepository _repo;
  late final UsersApi _usersApi;

  String? _accessToken;
  String? _refreshToken;
  AuthUser? _user;
  bool _hydrated = false;

  String? get accessToken => _accessToken;

  AuthUser? get user => _user;

  bool get isAuthenticated =>
      _accessToken != null && _accessToken!.isNotEmpty && _user != null;

  bool get isAdmin => user?.isAdmin ?? false;

  bool get hydrated => _hydrated;

  ApiClient get apiClient => _client;

  UsersApi get usersApi => _usersApi;

  Future<void> _handleUnauthorized() async {
    await logout(clearRemote: false);
  }

  Future<void> restoreSession() async {
    _accessToken = _storage.accessToken;
    _refreshToken = _storage.refreshToken;
    final snap = _storage.loadUserSnapshot();
    _user = snap != null ? AuthUser.fromJson(snap) : null;

    if (isAuthenticated) {
      try {
        final fresh = await _usersApi.fetchMe();
        _user = fresh;
        await _storage.saveUserSnapshot(fresh.toJson());
      } catch (_) {
        /** Keep snapshot unless tokens invalid — next API call handles 401. */
      }
    }
    _hydrated = true;
    notifyListeners();
  }

  Future<void> login(String email, String password) async {
    final result = await _repo.login(email: email, password: password);
    _accessToken = result.accessToken;
    _refreshToken = result.refreshToken;
    _user = result.user;
    await _storage.saveTokens(accessToken: _accessToken!, refreshToken: _refreshToken!);
    await _storage.saveUserSnapshot(_user!.toJson());
    notifyListeners();
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) =>
      _repo.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
      );

  Future<void> logout({bool clearRemote = true}) async {
    final rt = _refreshToken;
    _accessToken = null;
    _refreshToken = null;
    _user = null;
    await _storage.clearSession();
    if (clearRemote && rt != null && rt.isNotEmpty) {
      try {
        await _repo.logout(refreshToken: rt);
      } catch (_) {
        /** Best-effort revoke. */
      }
    }
    notifyListeners();
  }

  Future<void> applyProfile(AuthUser updated) async {
    _user = updated;
    await _storage.saveUserSnapshot(updated.toJson());
    notifyListeners();
  }
}
