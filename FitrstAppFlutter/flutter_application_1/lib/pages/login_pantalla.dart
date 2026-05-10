import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final FocusNode passwordFocusNode = FocusNode();

  bool isLoading = false;
  bool obscurePassword = true;
  String? errorMessage;

  void _handleEnterSubmit() {
    if (isLoading) return;

    if (userController.text.trim().isEmpty) {
      return;
    }

    if (passController.text.isEmpty) {
      passwordFocusNode.requestFocus();
      return;
    }

    login();
  }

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
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    userController.dispose();
    passController.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authThemeController = AuthThemeScope.of(context);
    final isDarkMode = authThemeController.isDarkMode;
    final colors = isDarkMode ? _darkColors : _lightColors;

    return Scaffold(
      body: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.enter): _handleEnterSubmit,
          const SingleActivator(LogicalKeyboardKey.numpadEnter):
              _handleEnterSubmit,
        },
        child: AnimatedContainer(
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
                color: colors.limeCream.withValues(
                  alpha: isDarkMode ? 0.12 : 0.35,
                ),
                size: 240,
              ),
            ),
            Positioned(
              top: 120,
              right: -80,
              child: _decorativeCircle(
                color: colors.tropicalTeal.withValues(alpha: 0.26),
                size: 190,
              ),
            ),
            Positioned(
              bottom: -100,
              right: -70,
              child: _decorativeCircle(
                color: colors.bondiBlue.withValues(alpha: 0.28),
                size: 280,
              ),
            ),
            Positioned(
              bottom: 90,
              left: -55,
              child: _decorativeCircle(
                color: colors.emerald.withValues(alpha: 0.20),
                size: 170,
              ),
            ),

            Positioned(
              top: 18,
              right: 18,
              child: _buildThemeButton(
                colors: colors,
                isDarkMode: isDarkMode,
                isLoading: isLoading,
                onTap: authThemeController.toggleTheme,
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
                                color: Colors.black.withValues(
                                  alpha: isDarkMode ? 0.38 : 0.16,
                                ),
                                blurRadius: 40,
                                offset: const Offset(0, 22),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildLogo(colors),

                              const SizedBox(height: 22),

                              Text(
                                "Bienvenido de nuevo",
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
                                "Gestiona tus tareas y contenedores desde un espacio más visual.",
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
                                obscureText: false,
                                colors: colors,
                                textInputAction: TextInputAction.next,
                                onSubmitted: (_) => _handleEnterSubmit(),
                              ),

                              const SizedBox(height: 16),

                              _buildInput(
                                controller: passController,
                                hint: "Contraseña",
                                icon: Icons.lock_outline_rounded,
                                obscureText: obscurePassword,
                                colors: colors,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) {
                                  if (!isLoading) login();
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
                                _buildErrorBox(errorMessage!, colors),
                              ],

                              const SizedBox(height: 24),

                              _buildLoginButton(colors),

                              const SizedBox(height: 22),

                              _buildDivider(colors),

                              const SizedBox(height: 20),

                              _buildRegisterButton(colors),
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
          color: colors.surface2.withValues(alpha: 0.46),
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

  Widget _buildLogo(_LoginColors colors) {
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
            colors.limeCream.withValues(alpha: 0.95),
            colors.emerald.withValues(alpha: 0.85),
            colors.tropicalTeal.withValues(alpha: 0.95),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.surface2.withValues(alpha: 0.34),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1.2,
          ),
        ),
        child: ClipOval(
          child: Image.asset(
            "iconowapo2.png",
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) {
              return Icon(
                Icons.grid_view_rounded,
                size: 48,
                color: colors.text,
              );
            },
          ),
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
    TextInputAction? textInputAction,
    void Function(String)? onSubmitted,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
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
          color: colors.textMuted.withValues(alpha: 0.78),
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(
          icon,
          color: colors.primary,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: colors.surface2.withValues(alpha: 0.42),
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
            color: colors.primary.withValues(alpha: 0.85),
            width: 1.7,
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBox(String message, _LoginColors colors) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: colors.error.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: colors.error.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            color: colors.error,
            size: 21,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: colors.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton(_LoginColors colors) {
    return SizedBox(
      width: double.infinity,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [
              colors.tropicalTeal,
              colors.bondiBlue,
              colors.cerulean,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: colors.primary.withValues(alpha: 0.32),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : login,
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
                      "Entrar ahora",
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

  Widget _buildDivider(_LoginColors colors) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: colors.border,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            "o",
            style: TextStyle(
              color: colors.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: colors.border,
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton(_LoginColors colors) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: isLoading
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => RegistroPage()),
                );
              },
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.text,
          side: BorderSide(color: colors.border, width: 1.3),
          backgroundColor: colors.surface2.withValues(alpha: 0.28),
          padding: const EdgeInsets.symmetric(vertical: 17),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(19),
          ),
        ),
        child: RichText(
          text: TextSpan(
            text: "¿No tienes cuenta? ",
            style: TextStyle(
              color: colors.textMuted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(
                text: "Regístrate",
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
