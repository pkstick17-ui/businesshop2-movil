import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Etiquetita de estado del negocio (estilo Meta):
///  * "Abierto": Soft blue con texto Dark blue (destacado).
///  * "Cerrado": Border con texto Muted (estado neutro).
class EtiquetaAbierto extends StatelessWidget {
  final bool abierto;

  const EtiquetaAbierto({super.key, required this.abierto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: abierto ? AppColores.softBlue : AppColores.border,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        abierto ? 'Abierto' : 'Cerrado',
        style: AppTexto.meta.copyWith(
          fontSize: 12,
          color: abierto ? AppColores.darkBlue : AppColores.muted,
        ),
      ),
    );
  }
}
