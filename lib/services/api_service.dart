import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/task.dart';
import '../models/user.dart';
import 'cache_service.dart';
import 'connectivity_service.dart';

class ApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com';
  static const String _tokenKey = 'access_token';

  final CacheService _cacheService = CacheService();
  final ConnectivityService _connectivityService = ConnectivityService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  bool lastLoadedFromCache = false;

  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=UTF-8',
        'User-Agent': 'Flutter Todo App',
      },
    ),
  )..interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.read(key: _tokenKey);
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
      LogInterceptor(
        requestBody: true,
        responseBody: false,
      ),
      InterceptorsWrapper(
        onError: (error, handler) async {
          final alreadyRetried =
              error.requestOptions.extra['retried'] == true;

          final shouldRetry =
              !alreadyRetried &&
              (error.type == DioExceptionType.connectionError ||
                  error.type == DioExceptionType.connectionTimeout ||
                  error.type == DioExceptionType.receiveTimeout ||
                  error.type == DioExceptionType.sendTimeout);

          if (shouldRetry) {
            try {
              error.requestOptions.extra['retried'] = true;
              final response = await _dio.fetch(error.requestOptions);
              return handler.resolve(response);
            } catch (e) {
              debugPrint('Retry failed: $e');
            }
          }

          handler.next(error);
        },
      ),
    ]);

  Future<List<Task>> getTasks({int? userId}) async {
    final online = await _connectivityService.isOnline();

    if (online) {
      try {
        final response = await _dio.get(
          '/todos',
          queryParameters: userId != null ? {'userId': userId} : null,
        );

        _checkDioResponse(response, 'Не вдалося завантажити задачі');

        final List<dynamic> data = response.data;
        final tasks = data
            .map((item) => Task.fromJson(Map<String, dynamic>.from(item)))
            .toList();

        lastLoadedFromCache = false;
        await _cacheService.saveTasks(tasks);

        return tasks;
      } catch (e) {
        final cachedTasks = await _cacheService.getTasks();
        if (cachedTasks.isNotEmpty) {
          lastLoadedFromCache = true;
          return userId == null
              ? cachedTasks
              : cachedTasks.where((task) => task.userId == userId).toList();
        }

        throw Exception(_mapError(e, 'Не вдалося завантажити задачі'));
      }
    }

    final cachedTasks = await _cacheService.getTasks();
    if (cachedTasks.isNotEmpty) {
      lastLoadedFromCache = true;
      return userId == null
          ? cachedTasks
          : cachedTasks.where((task) => task.userId == userId).toList();
    }

    throw Exception('Немає з\'єднання і кешованих задач');
  }

  Future<List<User>> getUsers() async {
    final online = await _connectivityService.isOnline();

    if (online) {
      try {
        final response = await _dio.get('/users');

        _checkDioResponse(response, 'Не вдалося завантажити користувачів');

        final List<dynamic> data = response.data;
        final users = data
            .map((item) => User.fromJson(Map<String, dynamic>.from(item)))
            .toList();

        await _cacheService.saveUsers(users);
        return users;
      } catch (e) {
        final cachedUsers = await _cacheService.getUsers();
        if (cachedUsers.isNotEmpty) {
          return cachedUsers;
        }

        throw Exception(_mapError(e, 'Не вдалося завантажити користувачів'));
      }
    }

    final cachedUsers = await _cacheService.getUsers();
    if (cachedUsers.isNotEmpty) {
      return cachedUsers;
    }

    throw Exception('Немає з\'єднання і кешованих користувачів');
  }

  Future<Task> createTask({
    required String title,
    required int userId,
    bool completed = false,
  }) async {
    final online = await _connectivityService.isOnline();
    if (!online) {
      throw Exception('Створення задачі доступне лише онлайн');
    }

    final response = await _dio.post(
      '/todos',
      data: {
        'title': title,
        'userId': userId,
        'completed': completed,
      },
    );

    _checkDioResponse(
      response,
      'Не вдалося створити задачу',
      allowedStatusCodes: [200, 201],
    );

    return Task.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<Task> updateTask(Task task) async {
    final online = await _connectivityService.isOnline();
    if (!online) {
      throw Exception('Редагування задачі доступне лише онлайн');
    }

    final response = await _dio.put(
      '/todos/${task.id}',
      data: task.toJson(),
    );

    _checkDioResponse(response, 'Не вдалося оновити задачу');

    return Task.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<void> patchTaskStatus({
    required int id,
    required bool completed,
  }) async {
    final online = await _connectivityService.isOnline();
    if (!online) {
      throw Exception('Оновлення статусу доступне лише онлайн');
    }

    final response = await _dio.patch(
      '/todos/$id',
      data: {
        'completed': completed,
      },
    );

    _checkDioResponse(response, 'Не вдалося оновити статус задачі');
  }

  Future<bool> deleteTask(int id) async {
    final online = await _connectivityService.isOnline();
    if (!online) {
      throw Exception('Видалення доступне лише онлайн');
    }

    final response = await _dio.delete('/todos/$id');

    _checkDioResponse(response, 'Не вдалося видалити задачу');

    return true;
  }

  Future<void> syncTasksCache(List<Task> tasks) async {
    await _cacheService.saveTasks(tasks);
  }

  Future<String?> getCacheTime() async {
    return _cacheService.getUpdatedAt();
  }

  void _checkDioResponse(
    Response response,
    String errorMessage, {
    List<int> allowedStatusCodes = const [200],
  }) {
    if (!allowedStatusCodes.contains(response.statusCode)) {
      throw Exception('$errorMessage. Код: ${response.statusCode}');
    }
  }

  String _mapError(Object error, String fallback) {
    if (error is DioException) {
      if (error.response?.statusCode != null) {
        return '$fallback. Код: ${error.response!.statusCode}';
      }
      return fallback;
    }

    final text = error.toString();
    if (text.startsWith('Exception: ')) {
      return text.replaceFirst('Exception: ', '');
    }

    return fallback;
  }
}