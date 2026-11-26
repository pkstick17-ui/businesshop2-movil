import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Mensaje centrado con un emoji grande, como
/// "🔍 Todavía no hay productos aquí" o "📍 Selecciona tu municipio".
/// Título en H3 (módulo) y mensaje en Cuerpo con color Muted.
class EstadoVacio extends StatelessWidget {
  final String emoji;
  final String titulo;
  final String mensaje;

  /// Botón opcional debajo del mensaje.
  final Widget? accion;

  /// true = se centra en todo el espacio disponible (pantalla completa).
  /// false = se usa dentro de una lista.
  final bool centrado;

  const EstadoVacio({
    super.key,
    required this.emoji,
    required this.titulo,
    required this.mensaje,
    this.accion,
    this.centrado = true,
  });

  @override
  Widget build(BuildContext context) {
    final Widget contenido = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          Text(titulo, textAlign: TextAlign.center, style: AppTexto.h3),
          const SizedBox(height: 8),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: AppTexto.cuerpo.copyWith(color: AppColores.muted),
          ),
          if (accion != null) ...[
            const SizedBox(height: 24),
            accion!,
          ],
        ],
      ),
    );

    if (!centrado) return contenido;
    return Center(child: SingleChildScrollView(child: contenido));
  }
}
