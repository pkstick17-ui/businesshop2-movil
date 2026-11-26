import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Chip redondo de la pantalla Buscar: "Filtros", "🏪 Todos", "🍽️ Comida"...
///  * Seleccionado: Blue (enlace activo) con letra blanca.
///  * Normal: White con borde Border y texto Ink.
///  * Filtros: Soft blue (la guía lo reserva para filtros) con texto Navy.
class ChipCategoria extends StatelessWidget {
  final String texto;
  final String? emoji;
  final IconData? icono;
  final bool seleccionado;

  /// Estilo de filtro (lo usa el chip "Filtros").
  final bool esFiltro;
  final VoidCallback onTap;

  const ChipCategoria({
    super.key,
    required this.texto,
    this.emoji,
    this.icono,
    this.seleccionado = false,
    this.esFiltro = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color fondo = seleccionado
        ? AppColores.blue
        : (esFiltro ? AppColores.softBlue : AppColores.white);
    final Color borde = seleccionado ? AppColores.blue : AppColores.border;
    final Color colorTexto = seleccionado
        ? AppColores.white
        : (esFiltro ? AppColores.navy : AppColores.ink);

    return Material(
      color: fondo,
      shape: StadiumBorder(side: BorderSide(color: borde)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icono != null) Icon(icono, size: 20, color: colorTexto),
              if (emoji != null) Text(emoji!, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                texto,
                style: AppTexto.boton.copyWith(fontSize: 14, color: colorTexto),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
