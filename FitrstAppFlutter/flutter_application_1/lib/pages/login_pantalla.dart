import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../auth_theme_controller.dart';
import '../config/api.dart';
import 'home_pantalla.dart';
import 'registro_pantalla.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController userController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  bool isLoading = false;
  String? errorMessage;

  Future<void> login() async {
    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final response = await http.post(
        Uri.parse("${ApiConfig.baseUrl}/login"),
        headers: {"Content-Type": "application/x-www-form-urlencoded"},
        body: {
          "username": userController.text.trim(),
          "password": passController.text,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final String token = data["access_token"];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString("token", token);

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomePage()),
        );
        return;
      }

      if (!mounted) return;

      setState(() {
        errorMessage = "Usuario o contraseña incorrectos";
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = "No se pudo conectar con el servidor";
      });
    } finally {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    userController.dispose();
    passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authThemeController = AuthThemeScope.of(context);
    final isDarkMode = authThemeController.isDarkMode;
    final colors = isDarkMode ? _darkColors : _lightColors;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.background, colors.surface],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -80,
              left: -60,
              child: _blurCircle(colors.primary.withOpacity(0.14), 220),
            ),
            Positioned(
              bottom: -100,
              right: -80,
              child: _blurCircle(colors.primary.withOpacity(0.10), 240),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 430),
                    child: Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: colors.card,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: colors.border, width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(
                              isDarkMode ? 0.28 : 0.10,
                            ),
                            blurRadius: 32,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: InkWell(
                              onTap: isLoading
                                  ? null
                                  : authThemeController.toggleTheme,
                              borderRadius: BorderRadius.circular(100),
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: colors.surface2,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: colors.border),
                                ),
                                child: Icon(
                                  isDarkMode
                                      ? Icons.light_mode_outlined
                                      : Icons.dark_mode_outlined,
                                  color: colors.text,
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          //_buildLogo(colors),
                          _buildLogo(
                            colors,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.asset(
                                "iconowapo2.png",
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                          Text(
                            "Accede a tu cuenta",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                              color: colors.text,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Introduce tus credenciales para continuar.",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: colors.textMuted,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 30),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Nombre de usuario",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.text,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildInput(
                            controller: userController,
                            hint: "Tu usuario",
                            icon: Icons.person_outline,
                            obscureText: false,
                            colors: colors,
                          ),

                          const SizedBox(height: 18),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              "Contraseña",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: colors.text,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildInput(
                            controller: passController,
                            hint: "••••••••",
                            icon: Icons.lock_outline,
                            obscureText: true,
                            colors: colors,
                          ),

                          const SizedBox(height: 10),

                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: isLoading ? null : () {},
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                foregroundColor: colors.primary,
                              ),
                              child: const Text(
                                "¿Has olvidado tu contraseña?",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),

                          if (errorMessage != null) ...[
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: Colors.red.withOpacity(0.18),
                                ),
                              ),
                              child: Text(
                                errorMessage!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : login,
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: colors.primary,
                                foregroundColor: colors.textInverse,
                                disabledBackgroundColor: colors.primary
                                    .withOpacity(0.6),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 17,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      "Iniciar sesión",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 22),

                          Container(
                            padding: const EdgeInsets.only(top: 18),
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: colors.border),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  "¿No tienes una cuenta?",
                                  style: TextStyle(
                                    color: colors.textMuted,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SizedBox(
                                  width: double.infinity,
                                  child: OutlinedButton(
                                    onPressed: isLoading
                                        ? null
                                        : () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (_) => RegistroPage(),
                                              ),
                                            );
                                          },
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: colors.primary,
                                      side: BorderSide(color: colors.border),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 16,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: const Text(
                                      "Registrarse",
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 14),
                              ],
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
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required bool obscureText,
    required _LoginColors colors,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      style: TextStyle(color: colors.text, fontSize: 16),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: colors.textMuted.withOpacity(0.75)),
        prefixIcon: Icon(icon, color: colors.textMuted),
        filled: true,
        fillColor: colors.surface2,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 18,
          horizontal: 16,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: colors.primary.withOpacity(0.7),
            width: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildLogo(_LoginColors colors, {Widget? child}) {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.primary.withOpacity(0.16), colors.surface2],
        ),
        border: Border.all(color: colors.primary.withOpacity(0.18)),
      ),
      child: Center(
        child:
            child ??
            Icon(
              Icons.image_outlined, // placeholder por defecto
              size: 48,
              color: colors.primary.withOpacity(0.6),
            ),
      ),
    );
  }

  Widget _blurCircle(Color color, double size) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

class _LoginColors {
  final Color background;
  final Color surface;
  final Color surface2;
  final Color card;
  final Color border;
  final Color text;
  final Color textMuted;
  final Color textInverse;
  final Color primary;

  const _LoginColors({
    required this.background,
    required this.surface,
    required this.surface2,
    required this.card,
    required this.border,
    required this.text,
    required this.textMuted,
    required this.textInverse,
    required this.primary,
  });
}

const _lightColors = _LoginColors(
  background: Color(0xFFF7F6F2),
  surface: Color(0xFFF9F8F5),
  surface2: Color(0xFFFBFBF9),
  card: Color(0xF2FBFBF9),
  border: Color(0xFFD4D1CA),
  text: Color(0xFF28251D),
  textMuted: Color(0xFF6E6B64),
  textInverse: Color(0xFFF9F8F4),
  primary: Color(0xFF01696F),
);

const _darkColors = _LoginColors(
  background: Color(0xFF171614),
  surface: Color(0xFF1C1B19),
  surface2: Color(0xFF201F1D),
  card: Color(0xF21C1B19),
  border: Color(0xFF393836),
  text: Color(0xFFE2E0DC),
  textMuted: Color(0xFFA7A39C),
  textInverse: Color(0xFF171614),
  primary: Color(0xFF4F98A3),
);
