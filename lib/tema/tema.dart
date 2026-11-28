import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'colores.dart';
import 'tipografia.dart';

/// Tema general de la app, armado con la guía de estilo:
/// paleta azul (colores.dart) y tipografía Poppins (tipografia.dart).
ThemeData temaBusinessShop() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: AppTexto.familia,
    fontFamilyFallback: AppTexto.respaldo,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColores.blue,
      primary: AppColores.blue,
      onPrimary: AppColores.white,
      secondary: AppColores.darkBlue,
      surface: AppColores.white,
      onSurface: AppColores.ink,
      onSurfaceVariant: AppColores.muted,
      outline: AppColores.border,
      outlineVariant: AppColores.border,
    ),
    scaffoldBackgroundColor: AppColores.page,
    textTheme: const TextTheme(
      displayLarge: AppTexto.h1,
      headlineMedium: AppTexto.h2,
      titleLarge: AppTexto.h3,
      bodyLarge: AppTexto.cuerpo,
      bodyMedium: AppTexto.cuerpo,
      labelLarge: AppTexto.boton,
      labelSmall: AppTexto.meta,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColores.white,
      foregroundColor: AppColores.navy,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      toolbarHeight: 68,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: AppTexto.h3,
      shape: Border(bottom: BorderSide(color: AppColores.border)),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColores.border,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColores.navy,
      contentTextStyle: AppTexto.cuerpo.copyWith(color: AppColores.white),
    ),
  );
}
