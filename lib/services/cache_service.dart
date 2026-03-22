import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';
import '../models/user.dart';

class CacheService {
  static const String _tasksKey = 'cached_tasks';
  static const String _usersKey = 'cached_users';
  static const String _updatedAtKey = 'cache_updated_at';

  Future<void> saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(
      tasks.map((task) => task.toJson()).toList(),
    );

    await prefs.setString(_tasksKey, jsonString);
    await prefs.setString(_updatedAtKey, DateTime.now().toIso8601String());
  }

  Future<List<Task>> getTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_tasksKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(jsonString) as List<dynamic>;

    return decoded
        .map((item) => Task.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> saveUsers(List<User> users) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(
      users.map((user) => user.toJson()).toList(),
    );

    await prefs.setString(_usersKey, jsonString);
  }

  Future<List<User>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_usersKey);

    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(jsonString) as List<dynamic>;

    return decoded
        .map((item) => User.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<String?> getUpdatedAt() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_updatedAtKey);
  }
}