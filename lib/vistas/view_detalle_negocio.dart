import 'package:flutter/material.dart';

import '../modelos/negocio.dart';
import '../modelos/producto.dart';
import '../tema/colores.dart';
import '../tema/tipografia.dart';
import 'widgets/avatar_emoji.dart';
import 'widgets/encabezado_seccion.dart';
import 'widgets/etiqueta_abierto.dart';
import 'widgets/hoja_telefono.dart';
import 'widgets/item_producto.dart';

/// Detalle de un negocio: datos de contacto y sus productos.
class ViewDetalleNegocio extends StatelessWidget {
  final Negocio negocio;

  const ViewDetalleNegocio({super.key, required this.negocio});

  @override
  Widget build(BuildContext context) {
    final List<Producto> productos = Producto.porNegocio(negocio.id);

    return Scaffold(
      appBar: AppBar(title: Text(negocio.nombre)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          // Encabezado: nombre en H2 (título principal de la pantalla)
          Container(
            color: AppColores.white,
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
            child: Column(
              children: [
                AvatarEmoji(emoji: negocio.emoji, tamano: 88),
                const SizedBox(height: 14),
                Text(negocio.nombre, textAlign: TextAlign.center, style: AppTexto.h2),
                const SizedBox(height: 4),
                Text(
                  '${negocio.categoria.emoji} ${negocio.categoria.nombre}',
                  style: AppTexto.meta,
                ),
                const SizedBox(height: 10),
                EtiquetaAbierto(abierto: negocio.abierto),
              ],
            ),
          ),

          // Información
          const EncabezadoSeccion('Información', fondo: AppColores.page),
          Material(
            color: AppColores.white,
            child: Column(
              children: [
                _dato('📍', 'Dirección', negocio.direccion),
                const Divider(height: 1, indent: 64),
                _dato('🕒', 'Horario', negocio.horario),
                const Divider(height: 1, indent: 64),
                _dato(
                  '📞',
                  'Teléfono (toca para llamar o copiar)',
                  negocio.telefono,
                  onTap: () => mostrarOpcionesTelefono(
                    context,
                    titulo: negocio.nombre,
                    telefono: negocio.telefono,
                  ),
                ),
              ],
            ),
          ),

          // Acerca de
          const EncabezadoSeccion('Acerca de', fondo: AppColores.page),
          Container(
            color: AppColores.white,
            padding: const EdgeInsets.all(16),
            child: Text(negocio.descripcion, style: AppTexto.cuerpo),
          ),

          // Productos
          EncabezadoSeccion('Productos (${productos.length})', fondo: AppColores.page),
          if (productos.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Este negocio aún no tiene productos publicados.',
                style: AppTexto.cuerpo,
              ),
            )
          else
            for (final Producto p in productos)
              ItemProducto(producto: p, mostrarNegocio: false),
        ],
      ),
    );
  }

  Widget _dato(String emoji, String etiqueta, String valor, {VoidCallback? onTap}) {
    return ListTile(
      onTap: onTap,
      leading: Text(emoji, style: const TextStyle(fontSize: 22)),
      title: Text(etiqueta, style: AppTexto.meta),
      subtitle: Text(
        valor,
        style: onTap == null
            ? AppTexto.cuerpo
            : AppTexto.boton.copyWith(color: AppColores.blue),
      ),
      trailing: onTap == null
          ? null
          : const Icon(Icons.call_rounded, size: 18, color: AppColores.blue),
    );
  }
}
