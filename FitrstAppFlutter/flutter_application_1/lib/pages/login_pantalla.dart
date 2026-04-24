import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api.dart';
import 'home_pantalla.dart';
import 'registro_pantalla.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  static const String _themePreferenceKey = "auth_dark_mode";

  final TextEditingController userController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  bool isLoading = false;
  bool isDarkMode = false;
  String? errorMessage;

  Color get _backgroundStart => isDarkMode ? const Color(0xFF171614) : const Color(0xFFF7F6F2);
  Color get _backgroundEnd => isDarkMode ? const Color(0xFF1C1B19) : const Color(0xFFF9F8F5);
  Color get _cardColor => isDarkMode ? const Color(0xEE201F1D) : const Color(0xEEF9F8F5);
  Color get _borderColor => isDarkMode ? const Color(0xFF393836) : const Color(0xFFD4D1CA);
  Color get _textColor => isDarkMode ? const Color(0xFFE2E0DC) : const Color(0xFF28251D);
  Color get _mutedTextColor => isDarkMode ? const Color(0xFFA7A39C) : const Color(0xFF6E6B64);
  Color get _primaryColor => isDarkMode ? const Color(0xFF4F98A3) : const Color(0xFF01696F);
  Color get _primaryHoverColor => isDarkMode ? const Color(0xFF67AAB4) : const Color(0xFF0C4E54);
  Color get _primaryHighlightColor => isDarkMode ? const Color(0xFF313B3B) : const Color(0xFFCEDCD8);
  Color get _inputFillColor => isDarkMode ? const Color(0xFF1C1B19) : const Color(0xFFF9F8F5);

  @override
  void initState() {
    super.initState();
    _loadThemePreference();
  }

  Future<void> login() async {
    if (userController.text.trim().isEmpty || passController.text.trim().isEmpty) {
      setState(() {
        errorMessage = "Introduce usuario y contrasena";
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    http.Response response;

    try {
      response = await http
          .post(
            Uri.parse("${ApiConfig.baseUrl}/login"),
            headers: {"Content-Type": "application/x-www-form-urlencoded"},
            body: {
              "username": userController.text.trim(),
              "password": passController.text,
            },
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

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final String token = data["access_token"];

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", token);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
      return;
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
      errorMessage = "Usuario o contrasena incorrectos";
    });
  }

  @override
  void dispose() {
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  Future<void> _loadThemePreference() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getBool(_themePreferenceKey);

    if (!mounted || savedTheme == null) return;

    setState(() {
      isDarkMode = savedTheme;
    });
  }

  Future<void> _toggleTheme() async {
    final newThemeValue = !isDarkMode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themePreferenceKey, newThemeValue);

    if (!mounted) return;

    setState(() {
      isDarkMode = newThemeValue;
    });
  }

  void _showForgotPasswordMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("La recuperacion de contrasena aun no esta implementada"),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(
        color: _textColor,
        fontWeight: FontWeight.w600,
      ),
      hintStyle: TextStyle(
        color: _mutedTextColor,
      ),
      filled: true,
      fillColor: _inputFillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: _primaryColor, width: 1.5),
      ),
    );
  }

  Widget _buildBackground() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_backgroundStart, _backgroundEnd],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            left: -80,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _primaryColor.withValues(alpha: 0.12),
              ),
            ),
          ),
          Positioned(
            right: -100,
            bottom: -120,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _primaryColor.withValues(alpha: 0.08),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: _borderColor.withValues(alpha: 0.7)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDarkMode ? 0.30 : 0.12),
                          blurRadius: 40,
                          offset: const Offset(0, 18),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.topRight,
                          child: IconButton(
                            onPressed: _toggleTheme,
                            style: IconButton.styleFrom(
                              backgroundColor: _inputFillColor,
                              shape: const CircleBorder(),
                              side: BorderSide(
                                color: _borderColor.withValues(alpha: 0.8),
                              ),
                            ),
                            icon: Icon(
                              isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                              color: _textColor,
                            ),
                            tooltip: isDarkMode ? "Activar modo claro" : "Activar modo oscuro",
                          ),
                        ),
                        const SizedBox(height: 8),
                        Column(
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(28),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    _primaryColor.withValues(alpha: 0.18),
                                    _inputFillColor,
                                  ],
                                ),
                                border: Border.all(
                                  color: _primaryColor.withValues(alpha: 0.18),
                                ),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.task_alt_rounded,
                                  size: 62,
                                  color: _primaryColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              "Accede a tu cuenta",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.8,
                                color: _textColor,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "Introduce tus credenciales para continuar.",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: _mutedTextColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),
                        TextField(
                          controller: userController,
                          decoration: _inputDecoration(
                            label: "Nombre de usuario",
                            hint: "Tu usuario",
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: passController,
                          obscureText: true,
                          decoration: _inputDecoration(
                            label: "Contrasena",
                            hint: "........",
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton(
                            onPressed: _showForgotPasswordMessage,
                            style: TextButton.styleFrom(
                              foregroundColor: _primaryColor,
                              padding: const EdgeInsets.only(top: 10),
                            ),
                            child: const Text(
                              "Has olvidado tu contrasena?",
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                        if (errorMessage != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _primaryColor,
                              disabledBackgroundColor: _primaryColor.withValues(alpha: 0.6),
                              foregroundColor: isDarkMode ? const Color(0xFF171614) : Colors.white,
                              elevation: 0,
                              shadowColor: _primaryColor.withValues(alpha: 0.22),
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ).copyWith(
                              overlayColor: WidgetStatePropertyAll(
                                _primaryHoverColor.withValues(alpha: 0.12),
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
                                    "Iniciar sesion",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextButton(
                          onPressed: isLoading
                              ? null
                              : () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const RegistroPage(),
                                    ),
                                  );

                                  if (!mounted) return;
                                  await _loadThemePreference();
                                },
                          style: TextButton.styleFrom(
                            foregroundColor: _textColor,
                          ),
                          child: RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: TextStyle(
                                fontSize: 14,
                                color: _mutedTextColor,
                              ),
                              children: [
                                const TextSpan(text: "No tienes cuenta? "),
                                TextSpan(
                                  text: "Registrate",
                                  style: TextStyle(
                                    color: _primaryColor,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.only(top: 18),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: _borderColor.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          child: Text(
                            "Pantalla base preparada para seguir ampliando el flujo de acceso.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: _mutedTextColor,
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
        ],
      ),
    );
  }
}
