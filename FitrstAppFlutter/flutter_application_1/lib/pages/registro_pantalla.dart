import 'package:flutter/material.dart';

import '../auth/auth_ui.dart';
import '../auth_theme_controller.dart';
import '../services/auth_service.dart';

/// `RegistroPage` es la pantalla donde un nuevo usuario puede crear su cuenta.
///
/// Se usa un `StatefulWidget` porque la interfaz cambia mientras el usuario
/// escribe en el formulario, mientras se envían los datos y cuando aparecen
/// mensajes de error o confirmación.
class RegistroPage extends StatefulWidget {
  const RegistroPage({super.key});

  @override
  State<RegistroPage> createState() => _RegistroPageState();
}

/// Esta clase guarda el estado dinámico de la pantalla de registro.
///
/// Aquí se controla todo lo que puede ir cambiando mientras el usuario
/// rellena el formulario:
///
/// - el contenido de los campos
/// - si la contraseña se ve o está oculta
/// - si el registro está en proceso
/// - si hay errores o mensajes de éxito
class _RegistroPageState extends State<RegistroPage> {
  /// Servicio encargado de comunicarse con la API de autenticación.
  ///
  /// Gracias a este objeto, la pantalla puede enviar al servidor
  /// los datos necesarios para crear una nueva cuenta.
  final AuthService _authService = AuthService();

  /// Controlador del campo de nombre de usuario.
  final TextEditingController userController = TextEditingController();

  /// Controlador del campo de correo electrónico.
  final TextEditingController emailController = TextEditingController();

  /// Controlador del campo de contraseña.
  final TextEditingController passController = TextEditingController();

  /// Indica si el registro se está enviando en este momento.
  ///
  /// Mientras sea `true`, se pueden desactivar botones y campos
  /// para evitar acciones repetidas.
  bool isLoading = false;

  /// Controla si la contraseña aparece oculta o visible.
  bool obscurePassword = true;

  /// Guarda un posible mensaje de error.
  ///
  /// Si algo sale mal durante el registro, este texto se mostrará
  /// al usuario en pantalla.
  String? errorMessage;

  /// Guarda un mensaje de éxito.
  ///
  /// Se usa para informar al usuario de que la cuenta se creó correctamente.
  String? successMessage;

  /// Intenta registrar una nueva cuenta con los datos escritos.
  ///
  /// Flujo general:
  ///
  /// 1. Oculta el teclado.
  /// 2. Comprueba que todos los campos estén completos.
  /// 3. Activa el estado de carga.
  /// 4. Limpia mensajes anteriores.
  /// 5. Envía los datos a la API.
  /// 6. Si hay error, lo muestra.
  /// 7. Si todo va bien, muestra un mensaje de éxito.
  /// 8. Espera un instante y vuelve a la pantalla anterior.
  ///
  /// La pequeña espera final sirve para que el usuario llegue a leer
  /// el mensaje de confirmación antes de salir de la pantalla.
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

  /// Libera los controladores cuando la pantalla se destruye.
  ///
  /// Esto ayuda a evitar fugas de memoria y mantiene la app
  /// más limpia internamente.
  @override
  void dispose() {
    userController.dispose();
    emailController.dispose();
    passController.dispose();
    super.dispose();
  }

  /// Construye toda la interfaz visual de la pantalla de registro.
  ///
  /// Aquí se monta el formulario completo usando el mismo sistema visual
  /// de autenticación que también usa la pantalla de login.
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
      /// Contenido principal del formulario de registro.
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
          /// Campo para escribir el nombre de usuario.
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
          /// Campo para escribir el correo electrónico.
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
          /// Campo para escribir la contraseña.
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
          /// Si hubo un error, se muestra aquí de forma destacada.
          if (errorMessage != null) ...[
            const SizedBox(height: 16),
            AuthMessageBox(
              message: errorMessage!,
              color: palette.error,
              icon: Icons.error_outline_rounded,
            ),
          ],
          /// Si el registro fue bien, se muestra un mensaje de confirmación.
          if (successMessage != null) ...[
            const SizedBox(height: 16),
            AuthMessageBox(
              message: successMessage!,
              color: palette.success,
              icon: Icons.check_circle_outline_rounded,
            ),
          ],
          const SizedBox(height: 24),
          /// Botón principal para crear la cuenta.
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
          /// Enlace para volver a la pantalla de login.
          _buildLoginLink(palette),
        ],
      ),
    );
  }

  /// Construye el botón circular para volver atrás.
  ///
  /// Se usa para regresar a la pantalla anterior, normalmente el login.
  ///
  /// Si el registro está cargando, el botón se desactiva
  /// para evitar interrumpir el proceso a mitad.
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

  /// Construye el icono principal de la pantalla de registro.
  ///
  /// Igual que el logo del login, esta pieza ayuda a dar identidad visual
  /// y hace que la pantalla resulte más clara y agradable.
  ///
  /// En este caso se usa un icono relacionado con crear un nuevo usuario.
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

  /// Construye el enlace que permite volver al login.
  ///
  /// Está pensado para usuarios que ya tienen cuenta y han llegado
  /// a esta pantalla por error o simplemente quieren regresar.
  ///
  /// Igual que otros controles, se desactiva mientras se está procesando
  /// el registro.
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
