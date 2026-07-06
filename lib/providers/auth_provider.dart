import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _service;
  User? _user;
  bool _loading = false;
  String? _error;

  AuthProvider(this._service);

  User? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isHolder => _user?.role == 'user'; // holder is a user role in this system

  Future<bool> login(String account, String password) async {
    _loading = true; _error = null; notifyListeners();
    try {
      await _service.login(account, password);
      _user = await _service.me();
      _loading = false; notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e); _loading = false; notifyListeners();
      return false;
    }
  }

  Future<bool> register(String username, String email, String password) async {
    _loading = true; _error = null; notifyListeners();
    try {
      await _service.register(username, email, password);
      _user = await _service.me();
      _loading = false; notifyListeners();
      return true;
    } catch (e) {
      _error = _extractError(e); _loading = false; notifyListeners();
      return false;
    }
  }

  Future<void> tryAutoLogin() async {
    if (!await _service.isLoggedIn) return;
    try {
      _user = await _service.me();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> logout() async {
    await _service.logout();
    _user = null;
    notifyListeners();
  }

  String _extractError(dynamic e) {
    if (e is Exception) {
      final msg = e.toString();
      if (msg.contains('401')) return '用户名或密码错误';
      if (msg.contains('409')) return '用户名或邮箱已存在';
      if (msg.contains('422')) return '输入数据不合法';
      return '网络错误，请稍后重试';
    }
    return '未知错误';
  }
}
