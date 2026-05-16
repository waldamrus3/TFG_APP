import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api.dart';
import '../config/api_routes.dart';

class AuthService {
  static const Duration _requestTimeout = Duration(seconds: 10);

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

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final token = (data['access_token'] ?? '') as String;
    if (token.isEmpty) {
      throw Exception('La API no devolvio un token valido');
    }

    return token;
  }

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
