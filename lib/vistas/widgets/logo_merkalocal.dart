import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';

/// Logotipo de texto "MerkaLocal".
/// Conserva sus colores propios: según la regla de origen de la guía,
/// los colores de los logos no forman parte de la paleta de la interfaz.
class LogoMerkaLocal extends StatelessWidget {
  final double tamano;

  const LogoMerkaLocal({super.key, this.tamano = 24});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: AppTexto.h3.copyWith(fontSize: tamano),
        children: const [
          TextSpan(text: 'Merka', style: TextStyle(color: AppColores.logoMerka)),
          TextSpan(text: 'Local', style: TextStyle(color: AppColores.logoLocal)),
        ],
      ),
    );
  }
}
