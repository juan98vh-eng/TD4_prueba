import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../utils/app_constants.dart';

/// Tema oscuro de la aplicación, inspirado en el rediseño "Salón 317"
/// (fondo azul-marino profundo, tarjetas translúcidas, semáforo de 3
/// estados: verde=operativo, rojo=falla, ámbar=mantenimiento).
class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppConstants.azulPrimario,
        brightness: Brightness.dark,
        primary: AppConstants.azulPrimario,
        secondary: AppConstants.verdeOperativo,
        error: AppConstants.rojoFalla,
        surface: AppConstants.superficieOscura,
      ),
      scaffoldBackgroundColor: AppConstants.fondoOscuro,
    );

    final textTheme = GoogleFonts.interTextTheme(base.textTheme).apply(
      bodyColor: AppConstants.textoClaro,
      displayColor: AppConstants.textoClaro,
    );

    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: AppConstants.fondoOscuro,
        foregroundColor: AppConstants.textoClaro,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: AppConstants.textoClaro,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: AppConstants.textoClaro),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: AppConstants.superficieOscura,
        selectedItemColor: AppConstants.azulPrimario,
        unselectedItemColor: AppConstants.textoSecundarioOscuro,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
      cardTheme: CardThemeData(
        color: AppConstants.superficieOscura,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: AppConstants.bordeOscuro),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.azulPrimario,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(AppConstants.alturaTactilMinima),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppConstants.textoClaro,
          side: BorderSide(color: AppConstants.bordeOscuro, width: 1.4),
          minimumSize: const Size.fromHeight(AppConstants.alturaTactilMinima),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppConstants.superficieOscuraAlt,
        hintStyle: TextStyle(color: AppConstants.textoSecundarioOscuro),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppConstants.bordeOscuro),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppConstants.bordeOscuro),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppConstants.azulPrimario, width: 1.6),
        ),
      ),
      dividerTheme: DividerThemeData(color: AppConstants.bordeOscuro, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppConstants.superficieOscuraAlt,
        contentTextStyle: const TextStyle(color: AppConstants.textoClaro),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}