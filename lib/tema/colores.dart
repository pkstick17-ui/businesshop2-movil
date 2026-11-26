import 'package:flutter/material.dart';

/// Paleta de la guía de estilo — "Primarios y neutros".
///
/// Regla de origen: estos valores son para la interfaz (componentes).
/// Los colores visibles dentro de logos e imágenes no forman parte de
/// esta paleta.
class AppColores {
  /// Encabezados, navegación, títulos y énfasis institucional.
  static const Color navy = Color(0xFF0B1B50);

  /// Acción primaria, enlaces activos y foco.
  static const Color blue = Color(0xFF2878F5);

  /// Hover, variantes de acción y acentos.
  static const Color darkBlue = Color(0xFF1467E8);

  /// Texto principal y datos de alta jerarquía.
  static const Color ink = Color(0xFF17203C);

  /// Texto secundario, metadatos y ayudas.
  static const Color muted = Color(0xFF667085);

  /// Fondo general de la aplicación.
  static const Color page = Color(0xFFEDF4FD);

  /// Destacados, filtros y llamadas informativas.
  static const Color softBlue = Color(0xFFEAF3FF);

  /// Superficies alternas y tarjetas suaves.
  static const Color pale = Color(0xFFF8FBFF);

  /// Tarjetas, formularios y contenido elevado.
  static const Color white = Color(0xFFFFFFFF);

  /// Divisores, bordes y estados neutros.
  static const Color border = Color(0xFFE1E8F2);

  // ---------------------------------------------------------------------------
  // Fuera de la paleta de interfaz
  // ---------------------------------------------------------------------------

  /// Colores del logotipo "MerkaLocal". Por la regla de origen, los colores
  /// de logos no forman parte de la paleta y se conservan.
  static const Color logoMerka = Color(0xFF16A34A);
  static const Color logoLocal = Color(0xFFF97316);

  /// Solo para la tarjeta de emergencias 911: la guía no define un color
  /// de alerta y aquí el rojo comunica peligro.
  static const Color alerta = Color(0xFFDC2626);
}
