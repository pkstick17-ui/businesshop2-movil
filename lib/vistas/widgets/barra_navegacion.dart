import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Barra inferior: Inicio, Buscar, [espacio para el botón +], Emergencias, Perfil.
/// Pestaña activa en Blue (enlace activo), inactivas en Muted.
/// Etiquetas con el estilo "nav" (13 px · 700).
class BarraNavegacion extends StatelessWidget {
  final int indiceActual;
  final ValueChanged<int> alSeleccionar;

  const BarraNavegacion({
    super.key,
    required this.indiceActual,
    required this.alSeleccionar,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColores.white,
      shape: const Border(top: BorderSide(color: AppColores.border)),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(
            children: [
              _item(0, Icons.home_outlined, Icons.home_rounded, 'Inicio'),
              _item(1, Icons.search_rounded, Icons.search_rounded, 'Buscar'),
              const SizedBox(width: 72), // hueco para el botón "+"
              _item(2, Icons.warning_amber_rounded, Icons.warning_rounded, 'Emergencias'),
              _item(3, Icons.person_outline_rounded, Icons.person_rounded, 'Perfil'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _item(int indice, IconData icono, IconData iconoActivo, String texto) {
    final bool activo = indice == indiceActual;
    final Color color = activo ? AppColores.blue : AppColores.muted;

    return Expanded(
      child: InkWell(
        onTap: () => alSeleccionar(indice),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(activo ? iconoActivo : icono, color: color, size: 26),
            const SizedBox(height: 3),
            // FittedBox encoge el texto si no cabe (p. ej. "Emergencias" en pantallas chicas)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(texto, style: AppTexto.nav.copyWith(color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
