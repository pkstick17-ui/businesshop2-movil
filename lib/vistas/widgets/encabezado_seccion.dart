import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Título pequeño en mayúsculas, como "EXPLORAR SIN CUENTA" o "SOPORTE".
/// Usa el estilo Meta (13 px · 600) en color Muted.
class EncabezadoSeccion extends StatelessWidget {
  final String texto;
  final Color fondo;

  const EncabezadoSeccion(this.texto, {super.key, this.fondo = AppColores.white});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: fondo,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        texto.toUpperCase(),
        style: AppTexto.meta.copyWith(letterSpacing: 1.2),
      ),
    );
  }
}
