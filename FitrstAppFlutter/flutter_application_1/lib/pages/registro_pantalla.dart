import 'package:flutter/material.dart';

import '../auth/auth_ui.dart';
import '../auth_theme_controller.dart';
import '../services/auth_service.dart';

class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

class _RegistroPageState extends State<RegistroPage> {
  final AuthService _authService = AuthService();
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
        errorMessage = 'Completa todos los campos';
        successMessage = null;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      await _authService.register(
        username: userController.text.trim(),
        email: emailController.text.trim(),
        password: passController.text.trim(),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
      return;
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
      successMessage = 'Cuenta creada correctamente';
    });

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    Navigator.pop(context);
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
    final palette = authPaletteFor(isDarkMode);

    return AuthScreenFrame(
      palette: palette,
      isDarkMode: isDarkMode,
      onToggleTheme: authThemeController.toggleTheme,
      blockThemeToggle: isLoading,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: _buildBackButton(palette),
          ),
          const SizedBox(height: 22),
          _buildRegisterIcon(palette),
          const SizedBox(height: 22),
          Text(
            'Crear cuenta',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 31,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
              color: palette.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Registrate para empezar a organizar tus tareas y espacios.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              color: palette.textMuted,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 28),
          AuthInput(
            controller: userController,
            hint: 'Nombre de usuario',
            icon: Icons.person_outline_rounded,
            palette: palette,
            enabled: !isLoading,
            keyboardType: TextInputType.text,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          AuthInput(
            controller: emailController,
            hint: 'Correo electronico',
            icon: Icons.email_outlined,
            palette: palette,
            enabled: !isLoading,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          AuthInput(
            controller: passController,
            hint: 'Contrasena',
            icon: Icons.lock_outline_rounded,
            palette: palette,
            enabled: !isLoading,
            obscureText: obscurePassword,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              if (!isLoading) {
                registrarse();
              }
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
                color: palette.textMuted,
              ),
            ),
          ),
          if (errorMessage != null) ...[
            const SizedBox(height: 16),
            AuthMessageBox(
              message: errorMessage!,
              color: palette.error,
              icon: Icons.error_outline_rounded,
            ),
          ],
          if (successMessage != null) ...[
            const SizedBox(height: 16),
            AuthMessageBox(
              message: successMessage!,
              color: palette.success,
              icon: Icons.check_circle_outline_rounded,
            ),
          ],
          const SizedBox(height: 24),
          AuthPrimaryButton(
            palette: palette,
            label: 'Crear cuenta',
            onPressed: registrarse,
            isLoading: isLoading,
            gradientColors: [
              palette.emerald,
              palette.tropicalTeal,
              palette.bondiBlue,
            ],
          ),
          const SizedBox(height: 20),
          _buildLoginLink(palette),
        ],
      ),
    );
  }

  Widget _buildBackButton(AuthPalette palette) {
    return InkWell(
      onTap: isLoading ? null : () => Navigator.pop(context),
      borderRadius: BorderRadius.circular(100),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: palette.surface2.withValues(alpha: 0.46),
          shape: BoxShape.circle,
          border: Border.all(color: palette.border),
        ),
        child: Icon(
          Icons.arrow_back_rounded,
          color: palette.text,
          size: 23,
        ),
      ),
    );
  }

  Widget _buildRegisterIcon(AuthPalette palette) {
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
            palette.limeCream.withValues(alpha: 0.95),
            palette.emerald.withValues(alpha: 0.85),
            palette.tropicalTeal.withValues(alpha: 0.95),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: palette.primary.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: palette.surface2.withValues(alpha: 0.34),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.35),
            width: 1.2,
          ),
        ),
        child: Icon(
          Icons.person_add_alt_1_rounded,
          size: 52,
          color: palette.text,
        ),
      ),
    );
  }

  Widget _buildLoginLink(AuthPalette palette) {
    return InkWell(
      onTap: isLoading ? null : () => Navigator.pop(context),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: RichText(
          text: TextSpan(
            text: 'Ya tienes cuenta? ',
            style: TextStyle(
              color: palette.textMuted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(
                text: 'Inicia sesion',
                style: TextStyle(
                  color: palette.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
