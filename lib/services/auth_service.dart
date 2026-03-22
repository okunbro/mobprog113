import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/auth_response.dart';

class AuthService {
  static const String _baseUrl = 'https://reqres.in/api';
  static const String _tokenKey = 'access_token';

  static const String _apiKey = 'reqres_c24378ec5afd47fb8b9ff64f41c13880';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      sendTimeout: const Duration(seconds: 15),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'User-Agent': 'flutter-task-manager/1.0',
      },
      validateStatus: (status) => status != null && status < 500,
    ),
  );

  Options _requestOptions() {
    final headers = <String, dynamic>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'User-Agent': 'flutter-task-manager/1.0',
    };

    if (_apiKey.isNotEmpty) {
      headers['x-api-key'] = _apiKey;
    }

    return Options(headers: headers);
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '/login',
      data: {
        'email': email,
        'password': password,
      },
      options: _requestOptions(),
    );

    if (response.statusCode != 200) {
      throw Exception(
        response.data is Map<String, dynamic>
            ? (response.data['error']?.toString() ??
                'Помилка входу: ${response.statusCode}')
            : 'Помилка входу: ${response.statusCode}',
      );
    }

    final authResponse = AuthResponse.fromJson(
      Map<String, dynamic>.from(response.data),
    );

    if (authResponse.token.isEmpty) {
      throw Exception('Токен не отримано');
    }

    await saveToken(authResponse.token);
    return authResponse;
  }

  Future<AuthResponse> register({
    required String email,
    required String password,
  }) async {
    final response = await _dio.post(
      '/register',
      data: {
        'email': email,
        'password': password,
      },
      options: _requestOptions(),
    );

    if (response.statusCode != 200) {
      throw Exception(
        response.data is Map<String, dynamic>
            ? (response.data['error']?.toString() ??
                'Помилка реєстрації: ${response.statusCode}')
            : 'Помилка реєстрації: ${response.statusCode}',
      );
    }

    final authResponse = AuthResponse.fromJson(
      Map<String, dynamic>.from(response.data),
    );

    if (authResponse.token.isEmpty) {
      throw Exception('Токен не отримано');
    }

    await saveToken(authResponse.token);
    return authResponse;
  }

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }
}