import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api.dart';
import '../config/api_routes.dart';
import '../config/app_storage_keys.dart';
import '../models/task_models.dart';

class TaskApiService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppStorageKeys.token);
  }

  Future<Map<String, String>> _authorizedHeaders() async {
    final token = await _getToken();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  String _parseError(http.Response response) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        if (body["detail"] is String) {
          return body["detail"] as String;
        }
        if (body["message"] is String) {
          return body["message"] as String;
        }
      }
    } catch (_) {}

    return "No se pudo completar la operacion";
  }

  Future<List<TaskListItem>> fetchTaskLists() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.taskLists}'),
      headers: await _authorizedHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => TaskListItem.fromJson(item as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  Future<List<ColorOption>> fetchColors() async {
    final response = await http.get(
      Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.colors}'),
      headers: await _authorizedHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }

    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => ColorOption.fromJson(item as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.id.compareTo(b.id));
  }

  Future<void> createTaskList({
    required String name,
    required int colorId,
    required String containerType,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.taskLists}'),
      headers: await _authorizedHeaders(),
      body: jsonEncode({
        "name": name,
        "color_id": colorId,
        "container_type": containerType,
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(_parseError(response));
    }
  }

  Future<void> updateTaskList({
    required int id,
    required String name,
    required int colorId,
    required String containerType,
  }) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.taskListById(id)}'),
      headers: await _authorizedHeaders(),
      body: jsonEncode({
        "name": name,
        "color_id": colorId,
        "container_type": containerType,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }
  }

  Future<void> deleteTaskList(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.taskListById(id)}'),
      headers: await _authorizedHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }
  }

  Future<void> createTask({
    required int taskListId,
    required String title,
    required int colorId,
    required bool completed,
    required String content,
    required DateTime? reminderAt,
  }) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.tasksByTaskList(taskListId)}'),
      headers: await _authorizedHeaders(),
      body: jsonEncode({
        "title": title,
        "color_id": colorId,
        "completed": completed,
        "content": content,
        "reminder_at": reminderAt?.toIso8601String(),
      }),
    );

    if (response.statusCode != 201) {
      throw Exception(_parseError(response));
    }
  }

  Future<void> updateTask({
    required TaskItem task,
    required int taskListId,
  }) async {
    final body = task.toJson()..["task_list_id"] = taskListId;

    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.taskById(task.id)}'),
      headers: await _authorizedHeaders(),
      body: jsonEncode(body),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }
  }

  Future<void> deleteTask(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.taskById(id)}'),
      headers: await _authorizedHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }
  }
}
