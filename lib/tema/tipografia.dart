import 'package:flutter/material.dart';

import 'colores.dart';

/// Jerarquía tipográfica de la guía de estilo (03 · Tipografía).
///
/// Familia: PoppinsLocal (Poppins incluida en assets/fonts), con respaldo
/// Poppins, "Segoe UI", Arial, sans-serif. Pesos principales: 400, 600 y 700.
///
/// | Nivel       | Tamaño   | Peso | Uso                          |
/// |-------------|----------|------|------------------------------|
/// | H1          | 48–54 px | 700  | Hero y títulos principales   |
/// | H2          | 30–34 px | 700  | Secciones principales        |
/// | H3          | 21–24 px | 700  | Tarjetas y módulos           |
/// | Cuerpo      | 16–19 px | 400  | Lectura continua             |
/// | Meta        | 12–14 px | 600  | Etiquetas y datos secundarios|
/// | Botón / nav | 13–15 px | 700  | Acciones y navegación        |
class AppTexto {
  static const String familia = 'PoppinsLocal';
  static const List<String> respaldo = ['Poppins', 'Segoe UI', 'Arial', 'sans-serif'];

  /// H1 · 48 px · 700. Pensado para pantallas anchas (tablet/web): en un
  /// celular de 360 px un título de 48 px no cabe, por eso las pantallas
  /// del teléfono usan H2 como título principal.
  static const TextStyle h1 = TextStyle(
    fontFamily: familia,
    fontFamilyFallback: respaldo,
    fontSize: 48,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: AppColores.navy,
  );

  /// H2 · 30 px · 700 · Secciones principales (título grande de cada pantalla).
  static const TextStyle h2 = TextStyle(
    fontFamily: familia,
    fontFamilyFallback: respaldo,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.2,
    color: AppColores.navy,
  );

  /// H3 · 21 px · 700 · Tarjetas, módulos y barra superior.
  static const TextStyle h3 = TextStyle(
    fontFamily: familia,
    fontFamilyFallback: respaldo,
    fontSize: 21,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: AppColores.navy,
  );

  /// Cuerpo · 16 px · 400 · Lectura continua.
  static const TextStyle cuerpo = TextStyle(
    fontFamily: familia,
    fontFamilyFallback: respaldo,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: AppColores.ink,
  );

  /// Meta · 13 px · 600 · Etiquetas y datos secundarios.
  static const TextStyle meta = TextStyle(
    fontFamily: familia,
    fontFamilyFallback: respaldo,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: AppColores.muted,
  );

  /// Botón · 15 px · 700 · Acciones.
  static const TextStyle boton = TextStyle(
    fontFamily: familia,
    fontFamilyFallback: respaldo,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// Nav · 13 px · 700 · Etiquetas de la barra inferior.
  static const TextStyle nav = TextStyle(
    fontFamily: familia,
    fontFamilyFallback: respaldo,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );
}
