import 'api_client.dart';
import '../models/user.dart';

class AuthService {
  final ApiClient _client;
  AuthService(this._client);

  Future<Map<String, dynamic>> login(String account, String password) async {
    final res = await _client.dio.post('/auth/login', data: {
      'account': account, 'password': password,
      'device': _client.deviceId(),
    });
    final data = res.data['data'];
    await _client.saveTokens(data['access_token'], data['refresh_token']);
    await _storeUserRole(data['user']['role']);
    return data;
  }

  Future<Map<String, dynamic>> register(String username, String email, String password) async {
    final res = await _client.dio.post('/auth/register', data: {
      'username': username, 'email': email, 'password': password,
      'device': _client.deviceId(),
    });
    final data = res.data['data'];
    await _client.saveTokens(data['access_token'], data['refresh_token']);
    await _storeUserRole(data['user']['role']);
    return data;
  }

  Future<User> me() async {
    final res = await _client.dio.get('/auth/me');
    return User.fromJson(res.data['data']);
  }

  Future<void> logout() async {
    try { await _client.dio.post('/auth/logout', data: {'device': _client.deviceId()}); } catch (_) {}
    await _client.clearTokens();
    await _clearUserRole();
  }

  Future<void> _storeUserRole(String role) async {
    await _client.storage.write(key: 'user_role', value: role);
  }

  Future<void> _clearUserRole() async {
    await _client.storage.delete(key: 'user_role');
  }

  Future<String?> get role => _client.storage.read(key: 'user_role');
  Future<bool> get isLoggedIn async => await _client.token != null;
}
