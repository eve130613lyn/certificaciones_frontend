import 'package:flutter/material.dart';

class AppColors {
  // Colores institucionales
  static const Color primary = Color(0xFF006847); // Verde institucional
  static const Color primaryDark = Color(0xFF004d35); // Verde más oscuro
  static const Color secondary = Color(0xFF27726C); // Verde azulado
  static const Color accent = Color(0xFFC9A227); // Dorado
  static const Color danger = Color(0xFF56212F); // Burdeos
  static const Color textPrimary = Color(0xFF000000); // Negro
  static const Color textSecondary = Color(0xFF4A4A4A); // Gris oscuro
  static const Color background = Color(0xFFFFFFFF); // Blanco
  static const Color cardBackground = Color(0xFFFFFFFF); // Blanco para tarjetas

  static const Color cream = Color.fromARGB(
    133,
    255,
    240,
    232,
  ); // Fondo cremita

  // Estados
  static const Color success = Color(0xFF27726C); // Verde azulado para éxito
  static const Color warning = Color(0xFFC9A227); // Dorado para advertencia
  static const Color error = Color(0xFF56212F); // Burdeos para error
  static const Color pending = Color(0xFFC9A227); // Dorado para pendiente
  static const Color completed = Color(0xFF006847); // Verde para realizado

  // Degradados
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accent, Color(0xFFB88C1F)],
  );

  static const LinearGradient dangerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [danger, Color(0xFF3E1822)],
  );
}
