import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_theme_controller.dart';
import 'config/app_storage_keys.dart';
import 'pages/login_pantalla.dart';
import 'pages/home_pantalla.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final initialDarkMode =
      prefs.getBool(AuthThemeController.preferenceKey) ?? false;

  runApp(MyApp(initialDarkMode: initialDarkMode));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.initialDarkMode});

  final bool initialDarkMode;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthThemeController _authThemeController = AuthThemeController(
    initialDarkMode: widget.initialDarkMode,
  );

  Future<bool> checkLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(AppStorageKeys.token) != null;
  }

  @override
  void dispose() {
    _authThemeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthThemeScope(
      controller: _authThemeController,
      child: MaterialApp(
        title: "TFG Tareitas",
        home: FutureBuilder(
          future: checkLogin(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.data == true) {
              return const HomePage();
            } else {
              return const LoginPage();
            }
          },
        ),
      ),
    );
  }
}
