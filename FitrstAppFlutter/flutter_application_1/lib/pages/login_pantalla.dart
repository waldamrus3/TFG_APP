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

/// `LoginPage` es la pantalla de inicio de sesión.
///
/// Esta es la puerta de entrada para usuarios que todavía no han accedido
/// a la aplicación.
///
/// Se usa un `StatefulWidget` porque la pantalla cambia mientras el usuario
/// escribe, mientras se está enviando el formulario y cuando aparece un error.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

/// Esta clase guarda el estado dinámico de la pantalla de login.
///
/// Aquí se controla todo lo que puede cambiar mientras el usuario
/// interactúa con el formulario, por ejemplo:
///
/// - el texto escrito en los campos
/// - si la contraseña se ve o está oculta
/// - si el login está cargando
/// - si debe mostrarse un error
class _LoginPageState extends State<LoginPage> {
  /// Servicio que se encarga de hablar con la API de autenticación.
  ///
  /// Gracias a este objeto, la pantalla puede enviar el usuario
  /// y la contraseña al servidor para comprobar si son correctos.
  final AuthService _authService = AuthService();

  /// Controlador del campo de nombre de usuario.
  ///
  /// Permite leer y manejar el texto que escribe el usuario.
  final TextEditingController userController = TextEditingController();

  /// Controlador del campo de contraseña.
  ///
  /// Igual que el anterior, sirve para acceder al texto del campo.
  final TextEditingController passController = TextEditingController();

  /// Nodo de foco del campo de contraseña.
  ///
  /// Se usa para mover el cursor automáticamente a ese campo
  /// cuando haga falta.
  final FocusNode passwordFocusNode = FocusNode();

  /// Indica si el formulario está enviándose.
  ///
  /// Mientras sea `true`, la pantalla puede desactivar botones
  /// y mostrar un indicador de carga.
  bool isLoading = false;

  /// Controla si la contraseña se muestra oculta o visible.
  ///
  /// Cuando es `true`, la contraseña aparece tapada con puntos
  /// u otros símbolos.
  bool obscurePassword = true;

  /// Guarda un posible mensaje de error.
  ///
  /// Si el login falla, aquí se almacena el texto
  /// para mostrárselo al usuario.
  String? errorMessage;

  /// Gestiona lo que ocurre al pulsar la tecla Enter.
  ///
  /// Esta función mejora la experiencia de uso con teclado.
  ///
  /// Hace varias comprobaciones:
  ///
  /// - si ya se está cargando, no hace nada
  /// - si el usuario está vacío, no continúa
  /// - si falta la contraseña, mueve el foco a ese campo
  /// - si todo está correcto, llama a `login()`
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

  /// Intenta iniciar sesión con los datos escritos por el usuario.
  ///
  /// Flujo general:
  ///
  /// 1. Oculta el teclado.
  /// 2. Activa el estado de carga.
  /// 3. Limpia errores anteriores.
  /// 4. Envía usuario y contraseña a la API.
  /// 5. Si la respuesta es correcta, guarda el token.
  /// 6. Lleva al usuario a la pantalla Home.
  /// 7. Si falla, muestra el error.
  /// 8. Al final, desactiva el estado de carga.
  ///
  /// `mounted` se comprueba para evitar actualizar la pantalla
  /// si ya no existe.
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

  /// Libera los recursos que ya no hacen falta cuando la pantalla se destruye.
  ///
  /// Esto es importante para evitar fugas de memoria y mantener
  /// la aplicación limpia internamente.
  @override
  void dispose() {
    userController.dispose();
    passController.dispose();
    passwordFocusNode.dispose();
    super.dispose();
  }

  /// Construye toda la interfaz visual de la pantalla de login.
  ///
  /// Aquí se crea el formulario completo usando componentes compartidos
  /// del sistema visual de autenticación.
  ///
  /// También se conecta la tecla Enter para que el usuario pueda
  /// enviar el formulario sin tocar el botón.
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
        /// Contenido principal del formulario de acceso.
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLogo(palette),
            const SizedBox(height: 22),
            Text(
              'Bienvenid@ de nuevo',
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
            /// Campo para escribir el nombre de usuario.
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
            /// Campo para escribir la contraseña.
            AuthInput(
              controller: passController,
              focusNode: passwordFocusNode,
              hint: 'Contraseña',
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
            /// Si hubo un error, se muestra aquí en una caja destacada.
            if (errorMessage != null) ...[
              const SizedBox(height: 16),
              AuthMessageBox(
                message: errorMessage!,
                color: palette.error,
                icon: Icons.error_outline_rounded,
              ),
            ],
            const SizedBox(height: 24),
            /// Botón principal para intentar iniciar sesión.
            AuthPrimaryButton(
              palette: palette,
              label: 'Entrar ahora',
              onPressed: login,
              isLoading: isLoading,
            ),
            const SizedBox(height: 22),
            _buildDivider(palette),
            const SizedBox(height: 20),
            /// Botón secundario para ir a la pantalla de registro.
            _buildRegisterButton(palette),
          ],
        ),
      ),
    );
  }

  /// Construye el bloque visual del logo superior.
  ///
  /// Este logo ayuda a dar identidad a la pantalla y a hacerla
  /// más agradable visualmente.
  ///
  /// Si la imagen no se puede cargar, se muestra un icono alternativo
  /// para que la interfaz no quede vacía.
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

  /// Crea una línea divisoria con una "o" en el centro.
  ///
  /// Se usa para separar visualmente el botón principal
  /// de la acción secundaria de registro.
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

  /// Construye el botón que lleva a la pantalla de registro.
  ///
  /// Se desactiva mientras el login está cargando para evitar
  /// acciones dobles o cambios de pantalla en mitad del proceso.
  ///
  /// Cuando el usuario lo pulsa, se abre `RegistroPage`.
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
