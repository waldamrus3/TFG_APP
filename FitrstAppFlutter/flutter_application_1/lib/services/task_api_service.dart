import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api.dart';
import '../config/api_routes.dart';
import '../config/app_storage_keys.dart';
import '../models/task_models.dart';

/// `TaskApiService` es el servicio encargado de toda la comunicación
/// entre la app y la API relacionada con contenedores, tareas y colores.
///
/// Su responsabilidad es pedir datos al servidor y enviar cambios cuando
/// el usuario crea, edita o elimina información.
///
/// Gracias a esta clase, las pantallas no necesitan escribir directamente
/// las peticiones HTTP y el código queda más ordenado.
class TaskApiService {
  /// Recupera el token de sesión guardado en el dispositivo.
  ///
  /// El token se guarda después de iniciar sesión y sirve para identificar
  /// al usuario frente a la API.
  ///
  /// Si no existe token, devuelve `null`.
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppStorageKeys.token);
  }

  /// Construye las cabeceras HTTP necesarias para llamar a la API.
  ///
  /// Siempre añade:
  ///
  /// - `Content-Type: application/json`
  ///
  /// Y si existe token, también añade:
  ///
  /// - `Authorization: Bearer ...`
  ///
  /// Esto permite que la API sepa quién está haciendo la petición.
  Future<Map<String, String>> _authorizedHeaders() async {
    final token = await _getToken();
    return {
      "Content-Type": "application/json",
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  /// Intenta extraer un mensaje de error claro desde la respuesta de la API.
  ///
  /// Si el servidor devuelve un JSON con campos como `detail` o `message`,
  /// esta función usa ese texto.
  ///
  /// Si no puede interpretar la respuesta, devuelve un mensaje genérico.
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

  /// Pide a la API todos los contenedores del usuario.
  ///
  /// Devuelve una lista de `TaskListItem`, que es el modelo que la app usa
  /// para representar cada contenedor con sus datos y su contenido.
  ///
  /// Si la respuesta no es correcta, lanza una excepción con el error.
  ///
  /// Al final ordena la lista por ID para mantener un orden estable.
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

  /// Pide a la API la lista de colores disponibles.
  ///
  /// Devuelve una lista de `ColorOption`, que luego la interfaz transforma
  /// en opciones visuales para mostrar al usuario.
  ///
  /// Igual que con los contenedores, si hay error se lanza una excepción
  /// y la lista se ordena por ID al final.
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

  /// Crea un nuevo contenedor en la API.
  ///
  /// Recibe los datos mínimos necesarios para crearlo:
  ///
  /// - nombre
  /// - color
  /// - tipo de contenedor
  ///
  /// Si la API no responde con código `201`, se considera un error.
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

  /// Actualiza un contenedor ya existente.
  ///
  /// Se identifica mediante su `id` y se envían los nuevos valores
  /// que deben sustituir a los anteriores.
  ///
  /// Si la API no responde con `200`, se lanza una excepción.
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

  /// Elimina un contenedor concreto a partir de su ID.
  ///
  /// Si la API no confirma la operación con código `200`,
  /// se lanza una excepción.
  Future<void> deleteTaskList(int id) async {
    final response = await http.delete(
      Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.taskListById(id)}'),
      headers: await _authorizedHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception(_parseError(response));
    }
  }

  /// Crea una nueva tarea, nota o recordatorio dentro de un contenedor.
  ///
  /// El parámetro `taskListId` indica en qué contenedor debe guardarse.
  ///
  /// Además, se envían los datos del elemento:
  ///
  /// - título
  /// - color
  /// - estado de completado
  /// - contenido
  /// - fecha de recordatorio, si existe
  ///
  /// `toIso8601String()` convierte la fecha a un formato estándar
  /// que la API puede entender fácilmente.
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

  /// Actualiza un elemento ya existente.
  ///
  /// Recibe un objeto `TaskItem` con toda la información actualizada
  /// y también el `taskListId` al que pertenece.
  ///
  /// Primero convierte la tarea a JSON con `toJson()`
  /// y luego añade manualmente `task_list_id`, porque la API lo necesita
  /// dentro del cuerpo de la petición.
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

  /// Elimina una tarea, nota o recordatorio a partir de su ID.
  ///
  /// Si la API no responde con `200`, se lanza una excepción.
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
