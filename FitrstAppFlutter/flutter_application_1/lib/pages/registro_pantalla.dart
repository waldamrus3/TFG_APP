import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import '../auth_theme_controller.dart';
import '../config/api.dart';

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final TextEditingController userController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  Future<void> registrarse() async {
    if (userController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        passController.text.trim().isEmpty) {
      setState(() {
        errorMessage = "Completa todos los campos";
        successMessage = null;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    http.Response response;

    try {
      response = await http
          .post(
            Uri.parse("${ApiConfig.baseUrl}/register"),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({
              "username": userController.text.trim(),
              "email": emailController.text.trim(),
              "password": passController.text.trim(),
            }),
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = "No se pudo conectar con la API";
      });
      return;
    }

    if (!mounted) return;

    if (response.statusCode == 200 || response.statusCode == 201) {
      setState(() {
        isLoading = false;
        successMessage = "Cuenta creada correctamente";
      });

      await Future<void>.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      Navigator.pop(context);
      return;
    }

    String message = "No se pudo completar el registro";

    try {
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic>) {
        if (data["detail"] is String) {
          message = data["detail"];
        } else if (data["message"] is String) {
          message = data["message"];
        }
      }
    } catch (_) {}

    setState(() {
      isLoading = false;
      errorMessage = message;
    });
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    required Color textColor,
    required Color mutedTextColor,
    required Color inputFillColor,
    required Color borderColor,
    required Color primaryColor,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: mutedTextColor),
      labelStyle: TextStyle(color: textColor),
      filled: true,
      fillColor: inputFillColor,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primaryColor, width: 1.5),
      ),
    );
  }

  @override
  void dispose() {
    userController.dispose();
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authThemeController = AuthThemeScope.of(context);
    final isDarkMode = authThemeController.isDarkMode;
    final backgroundStart =
        isDarkMode ? const Color(0xFF171614) : const Color(0xFFF7F6F2);
    final backgroundEnd =
        isDarkMode ? const Color(0xFF1C1B19) : const Color(0xFFF9F8F5);
    final cardColor =
        isDarkMode ? const Color(0xEE201F1D) : const Color(0xEEF9F8F5);
    final borderColor =
        isDarkMode ? const Color(0xFF393836) : const Color(0xFFD4D1CA);
    final textColor =
        isDarkMode ? const Color(0xFFE2E0DC) : const Color(0xFF28251D);
    final mutedTextColor =
        isDarkMode ? const Color(0xFFA7A39C) : const Color(0xFF6E6B64);
    final primaryColor =
        isDarkMode ? const Color(0xFF4F98A3) : const Color(0xFF01696F);
    final inputFillColor =
        isDarkMode ? const Color(0xFF1C1B19) : const Color(0xFFF9F8F5);

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [backgroundStart, backgroundEnd],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: borderColor),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDarkMode ? 0.30 : 0.12,
                        ),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(Icons.arrow_back),
                            color: textColor,
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: isLoading
                                ? null
                                : authThemeController.toggleTheme,
                            icon: Icon(
                              isDarkMode
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                            ),
                            color: textColor,
                            tooltip: isDarkMode
                                ? "Activar modo claro"
                                : "Activar modo oscuro",
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Icon(
                        Icons.person_add_alt_1_rounded,
                        size: 62,
                        color: primaryColor,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        "Crear cuenta",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Regístrate para empezar a usar la aplicación",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: mutedTextColor,
                        ),
                      ),
                      const SizedBox(height: 28),
                      TextField(
                        controller: userController,
                        style: TextStyle(color: textColor),
                        decoration: _inputDecoration(
                          label: "Usuario",
                          icon: Icons.person_outline,
                          textColor: textColor,
                          mutedTextColor: mutedTextColor,
                          inputFillColor: inputFillColor,
                          borderColor: borderColor,
                          primaryColor: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: emailController,
                        style: TextStyle(color: textColor),
                        decoration: _inputDecoration(
                          label: "Email",
                          icon: Icons.email_outlined,
                          textColor: textColor,
                          mutedTextColor: mutedTextColor,
                          inputFillColor: inputFillColor,
                          borderColor: borderColor,
                          primaryColor: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: passController,
                        obscureText: true,
                        style: TextStyle(color: textColor),
                        decoration: _inputDecoration(
                          label: "Contraseña",
                          icon: Icons.lock_outline,
                          textColor: textColor,
                          mutedTextColor: mutedTextColor,
                          inputFillColor: inputFillColor,
                          borderColor: borderColor,
                          primaryColor: primaryColor,
                        ),
                      ),
                      if (errorMessage != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      if (successMessage != null) ...[
                        const SizedBox(height: 14),
                        Text(
                          successMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : registrarse,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor:
                                isDarkMode ? const Color(0xFF171614) : Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "Crear cuenta",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
