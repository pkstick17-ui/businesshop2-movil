import 'package:flutter/material.dart';

import '../../modelos/negocio.dart';
import '../../tema/colores.dart';
import '../../tema/tipografia.dart';
import '../view_detalle_negocio.dart';
import 'avatar_emoji.dart';
import 'etiqueta_abierto.dart';

/// Tarjeta de un negocio (White con borde). Título en H3, datos en Meta.
/// Al tocarla abre su detalle.
class ItemNegocio extends StatelessWidget {
  final Negocio negocio;

  const ItemNegocio({super.key, required this.negocio});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        color: AppColores.white,
        clipBehavior: Clip.antiAlias,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: AppColores.border),
        ),
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ViewDetalleNegocio(negocio: negocio),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                AvatarEmoji(emoji: negocio.emoji, tamano: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        negocio.nombre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTexto.h3,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${negocio.categoria.emoji} ${negocio.categoria.nombre} · ${negocio.direccion}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTexto.meta,
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          EtiquetaAbierto(abierto: negocio.abierto),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              negocio.horario,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTexto.meta,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColores.muted),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
