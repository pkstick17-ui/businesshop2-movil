import 'dart:io';

import 'package:flutter/material.dart';

import '../../modelos/negocio.dart';
import '../../modelos/producto.dart';
import '../../tema/colores.dart';
import '../../tema/tipografia.dart';
import '../../utilidades/texto.dart';
import '../view_detalle_negocio.dart';
import 'avatar_emoji.dart';

/// Tarjeta de un producto con su precio.
/// Nombre en H3, negocio y unidad en Meta, precio en Dark blue (acento).
/// Si [mostrarNegocio] es true, muestra quién lo vende y al tocarla
/// abre el detalle de ese negocio.
class ItemProducto extends StatelessWidget {
  final Producto producto;
  final bool mostrarNegocio;

  const ItemProducto({
    super.key,
    required this.producto,
    this.mostrarNegocio = true,
  });

  @override
  Widget build(BuildContext context) {
    final Negocio? negocio = producto.negocio;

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
          onTap: (mostrarNegocio && negocio != null)
              ? () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ViewDetalleNegocio(negocio: negocio),
                    ),
                  );
                }
              : null,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                MiniaturaProducto(producto: producto),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        producto.nombre,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTexto.h3,
                      ),
                      if (mostrarNegocio && negocio != null)
                        Text(
                          negocio.nombre,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTexto.meta,
                        ),
                      Text('Precio por ${producto.unidad}', style: AppTexto.meta),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  formatoPrecio(producto.precio),
                  style: AppTexto.h3.copyWith(color: AppColores.darkBlue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Foto tomada con la cámara (si existe); si no, el emoji del producto.
class MiniaturaProducto extends StatelessWidget {
  final Producto producto;
  final double tamano;

  const MiniaturaProducto({super.key, required this.producto, this.tamano = 52});

  @override
  Widget build(BuildContext context) {
    final String? ruta = producto.foto;
    final Widget emoji = AvatarEmoji(emoji: producto.emoji, tamano: tamano);
    if (ruta == null) return emoji;
    return ClipRRect(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Image.file(
        File(ruta),
        width: tamano,
        height: tamano,
        fit: BoxFit.cover,
        // Decodifica la foto en tamaño pequeño (ahorra memoria).
        cacheWidth: (tamano * 3).round(),
        errorBuilder: (context, error, stackTrace) => emoji,
      ),
    );
  }
}
