import 'package:flutter/material.dart';

import '../../tema/colores.dart';

/// Botón redondo "+" en medio de la barra inferior.
/// Es la acción primaria de la app, por eso usa Blue.
class BotonPublicar extends StatelessWidget {
  final VoidCallback onPressed;

  const BotonPublicar({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 62,
      height: 62,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColores.blue,
        border: Border.all(color: AppColores.white, width: 4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x400B1B50), // Navy con transparencia
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          splashColor: AppColores.darkBlue,
          child: const Tooltip(
            message: 'Publicar',
            child: Icon(Icons.add_rounded, color: AppColores.white, size: 34),
          ),
        ),
      ),
    );
  }
}
