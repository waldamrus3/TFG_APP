import 'dart:convert';
import 'dart:ui';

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
  bool obscurePassword = true;
  String? errorMessage;
  String? successMessage;

  Future<void> registrarse() async {
    FocusScope.of(context).unfocus();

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
    final colors = isDarkMode ? _darkColors : _lightColors;

    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors.gradient,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              left: -70,
              child: _decorativeCircle(
                color: colors.limeCream.withOpacity(isDarkMode ? 0.12 : 0.35),
                size: 240,
              ),
            ),
            Positioned(
              top: 120,
              right: -80,
              child: _decorativeCircle(
                color: colors.tropicalTeal.withOpacity(0.26),
                size: 190,
              ),
            ),
            Positioned(
              bottom: -100,
              right: -70,
              child: _decorativeCircle(
                color: colors.bondiBlue.withOpacity(0.28),
                size: 280,
              ),
            ),
            Positioned(
              bottom: 90,
              left: -55,
              child: _decorativeCircle(
                color: colors.emerald.withOpacity(0.20),
                size: 170,
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(34),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          padding: const EdgeInsets.all(26),
                          decoration: BoxDecoration(
                            color: colors.card,
                            borderRadius: BorderRadius.circular(34),
                            border: Border.all(
                              color: colors.border,
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(
                                  isDarkMode ? 0.38 : 0.16,
                                ),
                                blurRadius: 40,
                                offset: const Offset(0, 22),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                children: [
                                  Align(
                                    alignment: Alignment.topLeft,
                                    child: _buildBackButton(colors),
                                  ),
                                  Align(
                                    alignment: Alignment.topRight,
                                    child: _buildThemeButton(
                                      colors: colors,
                                      isDarkMode: isDarkMode,
                                      isLoading: isLoading,
                                      onTap: authThemeController.toggleTheme,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 22),

                              _buildRegisterIcon(colors),

                              const SizedBox(height: 22),

                              Text(
                                "Crear cuenta",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 31,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.8,
                                  color: colors.text,
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                "Regístrate para empezar a organizar tus tareas y espacios.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  color: colors.textMuted,
                                  height: 1.45,
                                ),
                              ),

                              const SizedBox(height: 28),

                              _buildInput(
                                controller: userController,
                                hint: "Nombre de usuario",
                                icon: Icons.person_outline_rounded,
                                colors: colors,
                                obscureText: false,
                                keyboardType: TextInputType.text,
                                textInputAction: TextInputAction.next,
                              ),

                              const SizedBox(height: 16),

                              _buildInput(
                                controller: emailController,
                                hint: "Correo electrónico",
                                icon: Icons.email_outlined,
                                colors: colors,
                                obscureText: false,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                              ),

                              const SizedBox(height: 16),

                              _buildInput(
                                controller: passController,
                                hint: "Contraseña",
                                icon: Icons.lock_outline_rounded,
                                colors: colors,
                                obscureText: obscurePassword,
                                keyboardType: TextInputType.visiblePassword,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) {
                                  if (!isLoading) registrarse();
                                },
                                suffixIcon: IconButton(
                                  onPressed: isLoading
                                      ? null
                                      : () {
                                          setState(() {
                                            obscurePassword = !obscurePassword;
                                          });
                                        },
                                  icon: Icon(
                                    obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                    color: colors.textMuted,
                                  ),
                                ),
                              ),

                              if (errorMessage != null) ...[
                                const SizedBox(height: 16),
                                _buildMessageBox(
                                  message: errorMessage!,
                                  colors: colors,
                                  isError: true,
                                ),
                              ],

                              if (successMessage != null) ...[
                                const SizedBox(height: 16),
                                _buildMessageBox(
                                  message: successMessage!,
                                  colors: colors,
                                  isError: false,
                                ),
                              ],

                              const SizedBox(height: 24),

                              _buildRegisterButton(colors),

                              const SizedBox(height: 20),

                              _buildLoginLink(colors),
                            ],
                          ),
                        ),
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

  Widget _buildBackButton(_LoginColors colors) {
    return InkWell(
      onTap: isLoading ? null : () => Navigator.pop(context),
      borderRadius: BorderRadius.circular(100),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: colors.surface2.withOpacity(0.46),
          shape: BoxShape.circle,
          border: Border.all(color: colors.border),
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          color: colors.text,
          size: 23,
        ),
      ),
    );
  }

  Widget _buildThemeButton({
    required _LoginColors colors,
    required bool isDarkMode,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: isLoading ? null : onTap,
      borderRadius: BorderRadius.circular(100),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: colors.surface2.withOpacity(0.46),
          shape: BoxShape.circle,
          border: Border.all(color: colors.border),
        ),
        child: Icon(
          isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          color: colors.text,
          size: 22,
        ),
      ),
    );
  }

  Widget _buildRegisterIcon(_LoginColors colors) {
    return Container(
      width: 118,
      height: 118,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.limeCream.withOpacity(0.95),
            colors.emerald.withOpacity(0.85),
            colors.tropicalTeal.withOpacity(0.95),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withOpacity(0.35),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.surface2.withOpacity(0.34),
          border: Border.all(
            color: Colors.white.withOpacity(0.35),
            width: 1.2,
          ),
        ),
        child: Icon(
          Icons.person_add_alt_1_rounded,
          size: 52,
          color: colors.text,
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required _LoginColors colors,
    required bool obscureText,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    void Function(String)? onSubmitted,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      style: TextStyle(
        color: colors.text,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: colors.textMuted.withOpacity(0.78),
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(
          icon,
          color: colors.primary,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: colors.surface2.withOpacity(0.42),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 19,
          horizontal: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide(
            color: colors.primary.withOpacity(0.85),
            width: 1.7,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBox({
    required String message,
    required _LoginColors colors,
    required bool isError,
  }) {
    final messageColor = isError ? colors.error : colors.success;
    final icon = isError
        ? Icons.error_outline_rounded
        : Icons.check_circle_outline_rounded;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: messageColor.withOpacity(0.12),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: messageColor.withOpacity(0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: messageColor,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: messageColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterButton(_LoginColors colors) {
    return SizedBox(
      width: double.infinity,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              colors.emerald,
              colors.tropicalTeal,
              colors.bondiBlue,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withOpacity(0.32),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : registrarse,
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledBackgroundColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 23,
                  height: 23,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Crear cuenta",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 21,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildLoginLink(_LoginColors colors) {
    return InkWell(
      onTap: isLoading ? null : () => Navigator.pop(context),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: RichText(
          text: TextSpan(
            text: "¿Ya tienes cuenta? ",
            style: TextStyle(
              color: colors.textMuted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(
                text: "Inicia sesión",
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _decorativeCircle({
    required Color color,
    required double size,
  }) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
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
  final Color error;
  final Color success;

  final Color limeCream;
  final Color lightGreen;
  final Color lightGreen2;
  final Color emerald;
  final Color oceanMist;
  final Color tropicalTeal;
  final Color bondiBlue;
  final Color cerulean;
  final Color balticBlue;
  final Color yaleBlue;

  final List<Color> gradient;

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
    required this.error,
    required this.success,
    required this.limeCream,
    required this.lightGreen,
    required this.lightGreen2,
    required this.emerald,
    required this.oceanMist,
    required this.tropicalTeal,
    required this.bondiBlue,
    required this.cerulean,
    required this.balticBlue,
    required this.yaleBlue,
    required this.gradient,
  });
}

const _lightColors = _LoginColors(
  background: Color(0xFFD9ED92),
  surface: Color(0xFF99D98C),
  surface2: Color(0xFFFFFFFF),
  card: Color(0x99FFFFFF),
  border: Color(0x66FFFFFF),
  text: Color(0xFF184E77),
  textMuted: Color(0xFF1E6091),
  textInverse: Color(0xFFFFFFFF),
  primary: Color(0xFF168AAD),
  error: Color(0xFFE5484D),
  success: Color(0xFF168AAD),

  limeCream: Color(0xFFD9ED92),
  lightGreen: Color(0xFFB5E48C),
  lightGreen2: Color(0xFF99D98C),
  emerald: Color(0xFF76C893),
  oceanMist: Color(0xFF52B69A),
  tropicalTeal: Color(0xFF34A0A4),
  bondiBlue: Color(0xFF168AAD),
  cerulean: Color(0xFF1A759F),
  balticBlue: Color(0xFF1E6091),
  yaleBlue: Color(0xFF184E77),

  gradient: [
    Color(0xFFD9ED92),
    Color(0xFF76C893),
    Color(0xFF34A0A4),
    Color(0xFF168AAD),
  ],
);

const _darkColors = _LoginColors(
  background: Color(0xFF184E77),
  surface: Color(0xFF1E6091),
  surface2: Color(0xFF1A759F),
  card: Color(0x55184E77),
  border: Color(0x5534A0A4),
  text: Color(0xFFD9ED92),
  textMuted: Color(0xFFB5E48C),
  textInverse: Color(0xFF184E77),
  primary: Color(0xFF76C893),
  error: Color(0xFFFF6B6B),
  success: Color(0xFF99D98C),

  limeCream: Color(0xFFD9ED92),
  lightGreen: Color(0xFFB5E48C),
  lightGreen2: Color(0xFF99D98C),
  emerald: Color(0xFF76C893),
  oceanMist: Color(0xFF52B69A),
  tropicalTeal: Color(0xFF34A0A4),
  bondiBlue: Color(0xFF168AAD),
  cerulean: Color(0xFF1A759F),
  balticBlue: Color(0xFF1E6091),
  yaleBlue: Color(0xFF184E77),

  gradient: [
    Color(0xFF184E77),
    Color(0xFF1E6091),
    Color(0xFF1A759F),
    Color(0xFF34A0A4),
  ],
);