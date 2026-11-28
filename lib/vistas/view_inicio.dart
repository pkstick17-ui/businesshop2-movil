import 'package:flutter/material.dart';

import '../estado/app_estado.dart';
import '../modelos/categoria.dart';
import '../modelos/municipio.dart';
import '../modelos/negocio.dart';
import '../tema/colores.dart';
import '../tema/tipografia.dart';
import 'view_seleccionar_municipio.dart';
import 'widgets/avatar_emoji.dart';
import 'widgets/encabezado_seccion.dart';
import 'widgets/estado_vacio.dart';
import 'widgets/item_negocio.dart';
import 'widgets/logo_businesshop.dart';

/// Pestaña Inicio.
/// Sin municipio -> muestra "¿Dónde estás?".
/// Con municipio -> muestra categorías y negocios de ese municipio.
class ViewInicio extends StatelessWidget {
  /// Abre la pestaña Buscar filtrada por la categoría indicada.
  final ValueChanged<String> alBuscar;

  const ViewInicio({super.key, required this.alBuscar});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Municipio?>(
      valueListenable: AppEstado.municipio,
      builder: (context, municipio, child) {
        if (municipio == null) {
          return const ViewSeleccionarMunicipio();
        }
        return _inicio(context, municipio);
      },
    );
  }

  Widget _inicio(BuildContext context, Municipio municipio) {
    final List<Negocio> negocios = Negocio.porMunicipio(municipio.id);
    final List<Categoria> categorias =
        Categoria.all().where((c) => c.id != Categoria.idTodos).toList();

    return Scaffold(
      appBar: AppBar(
        title: const LogoBusinessShop(tamano: 22),
        actions: [
          Center(child: _BotonMunicipio(municipio: municipio)),
          const SizedBox(width: 12),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 56),
        children: [
          // Saludo + buscador
          Container(
            color: AppColores.white,
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hola 👋', style: AppTexto.cuerpo.copyWith(color: AppColores.muted)),
                Text('¿Qué buscas hoy en ${municipio.nombre}?', style: AppTexto.h3),
                const SizedBox(height: 16),
                _BuscadorFalso(onTap: () => alBuscar(Categoria.idTodos)),
              ],
            ),
          ),

          // Categorías
          const EncabezadoSeccion('Categorías', fondo: AppColores.page),
          SizedBox(
            height: 104,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: categorias.length,
              separatorBuilder: (context, index) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final Categoria c = categorias[index];
                return _TarjetaCategoria(
                  categoria: c,
                  onTap: () => alBuscar(c.id),
                );
              },
            ),
          ),

          // Negocios
          EncabezadoSeccion('Negocios en ${municipio.nombre}', fondo: AppColores.page),
          if (negocios.isEmpty)
            const EstadoVacio(
              centrado: false,
              emoji: '🏪',
              titulo: 'Todavía no hay negocios aquí',
              mensaje: 'Sé el primero en publicar tu negocio con el botón +',
            )
          else
            for (final Negocio n in negocios) ItemNegocio(negocio: n),
        ],
      ),
    );
  }
}

/// Botoncito "📍 Ocosingo ▾" de la barra superior para cambiar de municipio.
/// Soft blue (destacado) con texto Navy en estilo Botón.
class _BotonMunicipio extends StatelessWidget {
  final Municipio municipio;

  const _BotonMunicipio({required this.municipio});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColores.softBlue,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: () => ViewSeleccionarMunicipio.abrir(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('📍', style: TextStyle(fontSize: 15)),
              const SizedBox(width: 4),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: Text(
                  municipio.nombre,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTexto.boton.copyWith(fontSize: 14, color: AppColores.navy),
                ),
              ),
              const Icon(Icons.expand_more_rounded, size: 22, color: AppColores.navy),
            ],
          ),
        ),
      ),
    );
  }
}

/// Parece un campo de búsqueda, pero al tocarlo lleva a la pestaña Buscar.
class _BuscadorFalso extends StatelessWidget {
  final VoidCallback onTap;

  const _BuscadorFalso({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColores.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
        side: BorderSide(color: AppColores.border),
      ),
      child: InkWell(
        customBorder: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, color: AppColores.muted, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Buscar productos o negocios...',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTexto.cuerpo.copyWith(color: AppColores.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cuadrito de categoría con emoji y nombre (nombre en estilo Meta).
class _TarjetaCategoria extends StatelessWidget {
  final Categoria categoria;
  final VoidCallback onTap;

  const _TarjetaCategoria({required this.categoria, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 80,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(
          children: [
            const SizedBox(height: 4),
            AvatarEmoji(
              emoji: categoria.emoji,
              tamano: 58,
              fondo: AppColores.white,
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                categoria.nombre,
                style: AppTexto.meta.copyWith(color: AppColores.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
