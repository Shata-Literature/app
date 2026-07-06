import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/api_config.dart';

class ApiClient {
  late final Dio dio;
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  static const _tokenKey = 'access_token';
  static const _refreshKey = 'refresh_token';

  ApiClient() {
    final baseUrl = Platform.isAndroid ? ApiConfig.baseUrl : ApiConfig.iosBaseUrl;
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      headers: {'Content-Type': 'application/json'},
    ));
    _setupInterceptors();
  }

  void _setupInterceptors() {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await storage.read(key: _tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        // Idempotency key for write requests
        if (['POST', 'PUT', 'DELETE'].contains(options.method.toUpperCase())) {
          options.headers['Idempotency-Key'] = '${DateTime.now().millisecondsSinceEpoch}-${identityHashCode(options)}';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401 && !error.requestOptions.path.contains('/auth/')) {
          final refreshed = await _tryRefresh();
          if (refreshed) {
            final token = await storage.read(key: _tokenKey);
            error.requestOptions.headers['Authorization'] = 'Bearer $token';
            final response = await dio.fetch(error.requestOptions);
            return handler.resolve(response);
          }
        }
        handler.next(error);
      },
    ));
  }

  Future<bool> _tryRefresh() async {
    try {
      final refresh = await storage.read(key: _refreshKey);
      if (refresh == null) return false;
      final response = await Dio(BaseOptions(baseUrl: dio.options.baseUrl))
          .post('/auth/refresh', data: {'refresh_token': refresh});
      final data = response.data['data'];
      await Future.wait([
        storage.write(key: _tokenKey, value: data['access_token']),
        storage.write(key: _refreshKey, value: data['refresh_token']),
      ]);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    await Future.wait([
      storage.write(key: _tokenKey, value: accessToken),
      storage.write(key: _refreshKey, value: refreshToken),
    ]);
  }

  Future<void> clearTokens() async {
    await Future.wait([
      storage.delete(key: _tokenKey),
      storage.delete(key: _refreshKey),
    ]);
  }

  Future<String?> get token => storage.read(key: _tokenKey);

  String deviceId() {
    // Simple device ID — in production use device_info_plus
    return 'app:flutter:${Platform.operatingSystem}';
  }
}
