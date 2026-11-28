import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Logotipo de texto "BusinessSHOP": "Business" en Navy y "SHOP" en Blue,
/// los dos colores principales de la guía de estilo.
class LogoBusinessShop extends StatelessWidget {
  final double tamano;

  const LogoBusinessShop({super.key, this.tamano = 24});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AppTexto.h3.copyWith(fontSize: tamano),
        children: const [
          TextSpan(text: 'Business', style: TextStyle(color: AppColores.navy)),
          TextSpan(text: 'SHOP', style: TextStyle(color: AppColores.blue)),
        ],
      ),
    );
  }
}
