import 'package:flutter/material.dart';

/// Paleta y tema global. Las pantallas no definen colores sueltos.
class AppColors {
  static const background = Color(0xFF07080C);
  static const surface = Color(0xFF121622);
  static const cyan = Color(0xFF00F0FF);
  static const magenta = Color(0xFFFF2A6D);
  static const amber = Color(0xFFFFB800);
  static const green = Color(0xFF05FFA1);
  static const muted = Color(0xFF8A93A8);
}

class AppTheme {
  static ThemeData get dark {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Rajdhani',
      colorScheme: const ColorScheme.dark(
        primary: AppColors.cyan,
        onPrimary: AppColors.background,
        secondary: AppColors.magenta,
        surface: AppColors.surface,
        error: AppColors.magenta,
      ),
      scaffoldBackgroundColor: AppColors.background,
    );
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.white12),
    );

    return base.copyWith(
      // Los tamaños salen de Typography: el tema base los trae en null y
      // `apply(fontSizeFactor)` falla en modo debug.
      textTheme: Typography.englishLike2021
          .merge(Typography.material2021().white)
          .merge(base.textTheme)
          .apply(fontSizeFactor: 1.08),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: 'Orbitron',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
          color: AppColors.cyan,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Colors.white12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: AppColors.cyan, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          textStyle: const TextStyle(
            fontFamily: 'Orbitron',
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.cyan.withValues(alpha: 0.18),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? AppColors.cyan
                : AppColors.muted,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.cyan.withValues(alpha: 0.22),
        checkmarkColor: AppColors.cyan,
        labelStyle: const TextStyle(
          fontFamily: 'Rajdhani',
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        side: const BorderSide(color: Colors.white24),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFF1D2436),
        contentTextStyle: TextStyle(
          fontFamily: 'Rajdhani',
          fontSize: 16,
          color: Colors.white,
        ),
        actionTextColor: AppColors.cyan,
      ),
    );
  }
}
