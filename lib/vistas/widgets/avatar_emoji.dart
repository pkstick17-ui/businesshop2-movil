import 'package:flutter/material.dart';

import '../../tema/colores.dart';

/// Un emoji dentro de un círculo o cuadro redondeado de color.
/// Se usa para el 👋 del perfil, el 🛒 del logo, los negocios, etc.
class AvatarEmoji extends StatelessWidget {
  final String emoji;
  final double tamano;
  final Color fondo;
  final bool circular;

  const AvatarEmoji({
    super.key,
    required this.emoji,
    this.tamano = 56,
    this.fondo = AppColores.softBlue,
    this.circular = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fondo,
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular ? null : BorderRadius.circular(tamano * 0.28),
      ),
      // Los emojis son íconos, no texto: su tamaño depende del avatar.
      child: Text(emoji, style: TextStyle(fontSize: tamano * 0.48, height: 1.2)),
    );
  }
}
