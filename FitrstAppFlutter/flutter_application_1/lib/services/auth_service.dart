import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api.dart';
import '../config/api_routes.dart';

/// `AuthService` es el servicio encargado de la autenticación.
///
/// Un servicio es una clase cuya misión principal es hacer trabajo "de lógica"
/// o de comunicación con sistemas externos, en este caso la API.
///
/// Esta clase se ocupa de:
///
/// - iniciar sesión
/// - registrar nuevos usuarios
/// - interpretar errores que llegan desde el servidor
///
/// Gracias a esto, las pantallas como `login_pantalla.dart`
/// y `registro_pantalla.dart` no necesitan escribir directamente
/// el código de las peticiones HTTP.
class AuthService {
  /// Tiempo máximo que esperará una petición antes de darse por fallida.
  ///
  /// Esto evita que la app se quede esperando indefinidamente
  /// si el servidor tarda demasiado en responder.
  static const Duration _requestTimeout = Duration(seconds: 10);

  /// Intenta sacar un mensaje de error útil desde la respuesta de la API.
  ///
  /// Muchas APIs devuelven los errores en formato JSON.
  /// Por ejemplo, dentro de claves como:
  ///
  /// - `detail`
  /// - `message`
  ///
  /// Esta función intenta leer ese contenido para mostrarle al usuario
  /// un mensaje más claro y específico.
  ///
  /// Si no puede entender la respuesta, usa `fallbackMessage`,
  /// que es un mensaje de respaldo.
  String _parseError(http.Response response, {required String fallbackMessage}) {
    try {
      final body = jsonDecode(response.body);
      if (body is Map<String, dynamic>) {
        if (body['detail'] is String) {
          return body['detail'] as String;
        }
        if (body['message'] is String) {
          return body['message'] as String;
        }
      }
    } catch (_) {}

    return fallbackMessage;
  }

  /// Intenta iniciar sesión con un nombre de usuario y una contraseña.
  ///
  /// Flujo general:
  ///
  /// 1. Envía una petición `POST` al endpoint de login.
  /// 2. Manda los datos del formulario en el cuerpo de la petición.
  /// 3. Espera la respuesta de la API.
  /// 4. Si la API responde con error, lanza una excepción.
  /// 5. Si responde bien, extrae el token.
  /// 6. Devuelve ese token como texto.
  ///
  /// Ese token se usa después para guardar la sesión del usuario.
  ///
  /// Si la petición tarda demasiado, se lanza un error de tiempo de espera.
  /// Si no puede conectar con el servidor, también se lanza un error.
  Future<String> login({
    required String username,
    required String password,
  }) async {
    http.Response response;

    try {
      response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.login}'),
            headers: {'Content-Type': 'application/x-www-form-urlencoded'},
            body: {
              'username': username,
              'password': password,
            },
          )
          .timeout(_requestTimeout);
    } on TimeoutException {
      throw Exception('La solicitud tardo demasiado en responder');
    } catch (_) {
      throw Exception('No se pudo conectar con el servidor');
    }

    if (response.statusCode != 200) {
      throw Exception(
        _parseError(
          response,
          fallbackMessage: 'Usuario o contrasena incorrectos',
        ),
      );
    }

    /// Si la respuesta fue correcta, se convierte el JSON recibido
    /// en un mapa que Dart pueda entender.
    final data = jsonDecode(response.body) as Map<String, dynamic>;

    /// Se intenta leer el token de acceso dentro de `access_token`.
    ///
    /// Si no existe o viene vacío, se considera que la respuesta
    /// no es válida para iniciar sesión.
    final token = (data['access_token'] ?? '') as String;
    if (token.isEmpty) {
      throw Exception('La API no devolvio un token valido');
    }

    return token;
  }

  /// Intenta registrar una nueva cuenta en la API.
  ///
  /// Flujo general:
  ///
  /// 1. Envía una petición `POST` al endpoint de registro.
  /// 2. Manda username, email y password en formato JSON.
  /// 3. Espera la respuesta del servidor.
  /// 4. Si la respuesta indica error, lanza una excepción.
  /// 5. Si todo sale bien, simplemente termina sin devolver nada.
  ///
  /// Este método devuelve `Future<void>` porque su trabajo no es
  /// entregar datos a la pantalla, sino confirmar si el registro
  /// se pudo realizar o no.
  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    http.Response response;

    try {
      response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}${ApiRoutes.register}'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'username': username,
              'email': email,
              'password': password,
            }),
          )
          .timeout(_requestTimeout);
    } on TimeoutException {
      throw Exception('La solicitud tardo demasiado en responder');
    } catch (_) {
      throw Exception('No se pudo conectar con la API');
    }

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        _parseError(
          response,
          fallbackMessage: 'No se pudo completar el registro',
        ),
      );
    }
  }
}
