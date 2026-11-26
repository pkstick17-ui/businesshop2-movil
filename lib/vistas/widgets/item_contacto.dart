import 'package:flutter/material.dart';

import '../../modelos/contacto_emergencia.dart';
import '../../tema/colores.dart';
import '../../tema/tipografia.dart';
import 'avatar_emoji.dart';

/// Renglón del directorio de emergencias.
/// Nombre en Cuerpo, descripción en Meta y el teléfono con estilo de
/// Botón en Blue, porque al tocarlo se puede llamar o copiar (es una acción).
class ItemContacto extends StatelessWidget {
  final ContactoEmergencia contacto;
  final VoidCallback onTap;

  const ItemContacto({super.key, required this.contacto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColores.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              AvatarEmoji(
                emoji: contacto.emoji,
                tamano: 46,
                circular: true,
                fondo: contacto.esEmergencia ? AppColores.softBlue : AppColores.pale,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(contacto.nombre, style: AppTexto.cuerpo),
                    Text(
                      contacto.descripcion,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTexto.meta,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                contacto.telefono,
                style: AppTexto.boton.copyWith(color: AppColores.blue),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.call_rounded, size: 18, color: AppColores.blue),
            ],
          ),
        ),
      ),
    );
  }
}
