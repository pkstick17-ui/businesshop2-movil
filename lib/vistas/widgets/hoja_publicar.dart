import 'package:flutter/material.dart';

import '../../tema/colores.dart';
import '../../tema/tipografia.dart';
import 'avatar_emoji.dart';
import 'boton_principal.dart';

/// Hoja que sube desde abajo al tocar el botón "+".
/// Solo aparece cuando no hay sesión iniciada: invita a iniciarla.
void mostrarHojaPublicar(
  BuildContext context, {
  required VoidCallback alIniciarSesion,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: AppColores.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const AvatarEmoji(emoji: '🛍️', tamano: 76, circular: true),
              const SizedBox(height: 16),
              const Text(
                'Vende en BusinessSHOP',
                textAlign: TextAlign.center,
                style: AppTexto.h3,
              ),
              const SizedBox(height: 8),
              Text(
                'Inicia sesión para publicar tus productos o registrar tu negocio. Es gratis.',
                textAlign: TextAlign.center,
                style: AppTexto.cuerpo.copyWith(color: AppColores.muted),
              ),
              const SizedBox(height: 24),
              BotonPrincipal(
                texto: 'Iniciar sesión',
                onPressed: () {
                  Navigator.pop(context);
                  alIniciarSesion();
                },
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Ahora no',
                  style: AppTexto.boton.copyWith(color: AppColores.muted),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
