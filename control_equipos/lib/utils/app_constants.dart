import 'package:flutter/material.dart';

/// Constantes visuales y de negocio centralizadas.
class AppConstants {
  AppConstants._();

  // -------------------- Negocio --------------------
  static const String nombreSalonPorDefecto = 'Salón 317';
  static const int totalEquiposEsperados = 30;
  static const double alturaTactilMinima = 44.0;

  // -------------------- Fondo / superficies (tema oscuro) --------------------
  static const Color fondoOscuro = Color(0xFF0A1728);
  static const Color superficieOscura = Color(0xFF122238);
  static const Color superficieOscuraAlt = Color(0xFF17293F);
  static const Color bordeOscuro = Color(0xFF223A56);
  static const Color textoClaro = Color(0xFFF3F6FA);
  static const Color textoSecundarioOscuro = Color(0xFF8CA0B8);

  // -------------------- Acento --------------------
  static const Color azulPrimario = Color(0xFF3B82F6);
  static const Color azulPrimarioOscuro = Color(0xFF1D4ED8);

  // -------------------- Semáforo de 3 estados --------------------
  // Operativo (verde)
  static const Color verdeOperativo = Color(0xFF22C55E);
  static const Color verdeFondo = Color(0xFF12291D);
  static const Color verdeFondoClaro = Color(0xFFE8F5E9);
  static const Color verdeBorde = Color(0xFF1F5B3A);

  // Con falla (rojo)
  static const Color rojoFalla = Color(0xFFEF4444);
  static const Color rojoFondo = Color(0xFF2B1417);
  static const Color rojoFondoClaro = Color(0xFFFDECEA);
  static const Color rojoBorde = Color(0xFF6B2229);

  // Mantenimiento (ámbar)
  static const Color ambarMantenimiento = Color(0xFFF59E0B);
  static const Color ambarFondo = Color(0xFF2B2210);
  static const Color ambarFondoClaro = Color(0xFFFFF3E0);
  static const Color ambarBorde = Color(0xFF6B4F16);

  // -------------------- Legacy (tema claro, por si se reutiliza) ------------
  static const Color fondoApp = Color(0xFFF4F6F9);
  static const Color grisTexto = Color(0xFF5F6B7A);
  static const Color grisClaro = Color(0xFFEDEFF2);
}