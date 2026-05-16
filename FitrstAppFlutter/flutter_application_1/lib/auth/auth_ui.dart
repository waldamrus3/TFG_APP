import 'dart:ui';

import 'package:flutter/material.dart';

class AuthPalette {
  const AuthPalette({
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
}

const authLightPalette = AuthPalette(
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

const authDarkPalette = AuthPalette(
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

AuthPalette authPaletteFor(bool isDarkMode) {
  return isDarkMode ? authDarkPalette : authLightPalette;
}

class AuthScreenFrame extends StatelessWidget {
  const AuthScreenFrame({
    super.key,
    required this.palette,
    required this.isDarkMode,
    required this.onToggleTheme,
    required this.child,
    this.blockThemeToggle = false,
  });

  final AuthPalette palette;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;
  final Widget child;
  final bool blockThemeToggle;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: palette.gradient,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              left: -70,
              child: _AuthDecorativeCircle(
                color: palette.limeCream.withValues(
                  alpha: isDarkMode ? 0.12 : 0.35,
                ),
                size: 240,
              ),
            ),
            Positioned(
              top: 120,
              right: -80,
              child: _AuthDecorativeCircle(
                color: palette.tropicalTeal.withValues(alpha: 0.26),
                size: 190,
              ),
            ),
            Positioned(
              bottom: -100,
              right: -70,
              child: _AuthDecorativeCircle(
                color: palette.bondiBlue.withValues(alpha: 0.28),
                size: 280,
              ),
            ),
            Positioned(
              bottom: 90,
              left: -55,
              child: _AuthDecorativeCircle(
                color: palette.emerald.withValues(alpha: 0.20),
                size: 170,
              ),
            ),
            Positioned(
              top: 18,
              right: 18,
              child: AuthThemeButton(
                palette: palette,
                isDarkMode: isDarkMode,
                enabled: !blockThemeToggle,
                onTap: onToggleTheme,
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: AuthCard(
                      palette: palette,
                      isDarkMode: isDarkMode,
                      child: child,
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
}

class AuthCard extends StatelessWidget {
  const AuthCard({
    super.key,
    required this.palette,
    required this.isDarkMode,
    required this.child,
  });

  final AuthPalette palette;
  final bool isDarkMode;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(34),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.all(26),
          decoration: BoxDecoration(
            color: palette.card,
            borderRadius: BorderRadius.circular(34),
            border: Border.all(
              color: palette.border,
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
          child: child,
        ),
      ),
    );
  }
}

class AuthInput extends StatelessWidget {
  const AuthInput({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    required this.palette,
    this.focusNode,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.suffixIcon,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final AuthPalette palette;
  final FocusNode? focusNode;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffixIcon;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      enabled: enabled,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      maxLines: maxLines,
      style: TextStyle(
        color: palette.text,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(
          color: palette.textMuted.withValues(alpha: 0.78),
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(icon, color: palette.primary),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: palette.surface2.withValues(alpha: 0.42),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 19,
          horizontal: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide(
            color: palette.primary.withValues(alpha: 0.85),
            width: 1.7,
          ),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(19),
          borderSide: BorderSide(color: palette.border),
        ),
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.palette,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.gradientColors,
    this.icon = Icons.arrow_forward_rounded,
  });

  final AuthPalette palette;
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final List<Color>? gradientColors;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: gradientColors ??
                [
                  palette.tropicalTeal,
                  palette.bondiBlue,
                  palette.cerulean,
                ],
          ),
          boxShadow: [
            BoxShadow(
              color: palette.primary.withValues(alpha: 0.32),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: isLoading ? null : onPressed,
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
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(icon, size: 21),
                  ],
                ),
        ),
      ),
    );
  }
}

class AuthThemeButton extends StatelessWidget {
  const AuthThemeButton({
    super.key,
    required this.palette,
    required this.isDarkMode,
    required this.onTap,
    this.enabled = true,
  });

  final AuthPalette palette;
  final bool isDarkMode;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(100),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 260),
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: palette.surface2.withValues(alpha: 0.46),
          shape: BoxShape.circle,
          border: Border.all(color: palette.border),
        ),
        child: Icon(
          isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          color: palette.text,
          size: 22,
        ),
      ),
    );
  }
}

class AuthMessageBox extends StatelessWidget {
  const AuthMessageBox({
    super.key,
    required this.message,
    required this.color,
    required this.icon,
  });

  final String message;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthDecorativeCircle extends StatelessWidget {
  const _AuthDecorativeCircle({
    required this.color,
    required this.size,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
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
