import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

/// Temas Material 3 claro y oscuro construidos con ColorScheme.
class AppTheme {
  static final ThemeData claro = _construir(
    const ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.principalClaro,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE6E2FF),
      onPrimaryContainer: Color(0xFF2A1E8F),
      secondary: AppColors.principalClaro,
      onSecondary: Colors.white,
      error: AppColors.errorClaro,
      onError: Colors.white,
      surface: AppColors.superficieClara,
      onSurface: AppColors.textoClaro,
      onSurfaceVariant: AppColors.textoSecundarioClaro,
      outlineVariant: Color(0xFFE2E4EE),
      surfaceContainerHighest: Color(0xFFEEF0F8),
    ),
    fondo: AppColors.fondoClaro,
  );

  static final ThemeData oscuro = _construir(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.principalOscuro,
      onPrimary: Color(0xFF241A7A),
      primaryContainer: Color(0xFF3A3190),
      onPrimaryContainer: Color(0xFFE6E2FF),
      secondary: AppColors.principalOscuro,
      onSecondary: Color(0xFF241A7A),
      error: AppColors.errorOscuro,
      onError: Color(0xFF601410),
      surface: AppColors.superficieOscura,
      onSurface: AppColors.textoOscuro,
      onSurfaceVariant: AppColors.textoSecundarioOscuro,
      outlineVariant: Color(0xFF2E3140),
      surfaceContainerHighest: Color(0xFF262936),
    ),
    fondo: AppColors.fondoOscuro,
  );

  static ThemeData _construir(ColorScheme cs, {required Color fondo}) {
    final oscuro = cs.brightness == Brightness.dark;
    final bordes = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      scaffoldBackgroundColor: fondo,
      appBarTheme: AppBarTheme(
        backgroundColor: fondo,
        foregroundColor: cs.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        // Iconos de la barra de estado según el tema.
        systemOverlayStyle: oscuro
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: fondo,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
                systemNavigationBarColor: fondo,
              ),
      ),
      cardTheme: CardThemeData(
        color: cs.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: cs.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cs.surface,
        border: bordes,
        enabledBorder: bordes,
        focusedBorder: bordes.copyWith(
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
        errorBorder: bordes.copyWith(
          borderSide: BorderSide(color: cs.error, width: 1.5),
        ),
        focusedErrorBorder: bordes.copyWith(
          borderSide: BorderSide(color: cs.error, width: 1.5),
        ),
        hintStyle: TextStyle(color: cs.onSurfaceVariant),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cs.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: oscuro
            ? const Color(0xFF2E3140)
            : AppColors.textoClaro,
        contentTextStyle: TextStyle(
          color: oscuro ? AppColors.textoOscuro : Colors.white,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? cs.onPrimary
              : cs.onSurfaceVariant,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? cs.primary
              : cs.surfaceContainerHighest,
        ),
      ),
    );
  }
}
