import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthThemeController extends ChangeNotifier {
  static const String preferenceKey = "auth_dark_mode";

  AuthThemeController({required bool initialDarkMode})
      : _isDarkMode = initialDarkMode;

  bool _isDarkMode;

  bool get isDarkMode => _isDarkMode;

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(preferenceKey, _isDarkMode);
  }
}

class AuthThemeScope extends InheritedNotifier<AuthThemeController> {
  const AuthThemeScope({
    super.key,
    required AuthThemeController controller,
    required super.child,
  }) : super(notifier: controller);

  static AuthThemeController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthThemeScope>();
    assert(scope != null, "AuthThemeScope no encontrado en el arbol");
    return scope!.notifier!;
  }
}
