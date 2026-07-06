class ApiConfig {
  static const String baseUrl = 'http://10.0.2.2:8080/api/v1'; // Android emulator
  static const String iosBaseUrl = 'http://127.0.0.1:8080/api/v1'; // iOS simulator
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
