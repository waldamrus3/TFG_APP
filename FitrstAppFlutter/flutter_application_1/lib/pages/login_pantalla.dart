import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../auth/auth_ui.dart';
import '../auth_theme_controller.dart';
import '../config/app_assets.dart';
import '../config/app_storage_keys.dart';
import '../services/auth_service.dart';
import 'home_pantalla.dart';
import 'registro_pantalla.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final AuthService _authService = AuthService();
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
      final token = await _authService.login(
        username: userController.text.trim(),
        password: passController.text,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppStorageKeys.token, token);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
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
    final palette = authPaletteFor(isDarkMode);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.enter): _handleEnterSubmit,
        const SingleActivator(LogicalKeyboardKey.numpadEnter):
            _handleEnterSubmit,
      },
      child: AuthScreenFrame(
        palette: palette,
        isDarkMode: isDarkMode,
        onToggleTheme: authThemeController.toggleTheme,
        blockThemeToggle: isLoading,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLogo(palette),
            const SizedBox(height: 22),
            Text(
              'Bienvenido de nuevo',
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
              'Gestiona tus tareas y contenedores desde un espacio mas visual.',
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
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => _handleEnterSubmit(),
            ),
            const SizedBox(height: 16),
            AuthInput(
              controller: passController,
              focusNode: passwordFocusNode,
              hint: 'Contrasena',
              icon: Icons.lock_outline_rounded,
              palette: palette,
              enabled: !isLoading,
              obscureText: obscurePassword,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) {
                if (!isLoading) {
                  login();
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
            const SizedBox(height: 24),
            AuthPrimaryButton(
              palette: palette,
              label: 'Entrar ahora',
              onPressed: login,
              isLoading: isLoading,
            ),
            const SizedBox(height: 22),
            _buildDivider(palette),
            const SizedBox(height: 20),
            _buildRegisterButton(palette),
          ],
        ),
      ),
    );
  }

  Widget _buildLogo(AuthPalette palette) {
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
        child: ClipOval(
          child: Image.asset(
            AppAssets.authLogo,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) {
              return Icon(
                Icons.grid_view_rounded,
                size: 48,
                color: palette.text,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildDivider(AuthPalette palette) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 1,
            color: palette.border,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'o',
            style: TextStyle(
              color: palette.textMuted,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Container(
            height: 1,
            color: palette.border,
          ),
        ),
      ],
    );
  }

  Widget _buildRegisterButton(AuthPalette palette) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: isLoading
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegistroPage()),
                );
              },
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.text,
          side: BorderSide(color: palette.border, width: 1.3),
          backgroundColor: palette.surface2.withValues(alpha: 0.28),
          padding: const EdgeInsets.symmetric(vertical: 17),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(19),
          ),
        ),
        child: RichText(
          text: TextSpan(
            text: 'No tienes cuenta? ',
            style: TextStyle(
              color: palette.textMuted,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            children: [
              TextSpan(
                text: 'Registrate',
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
