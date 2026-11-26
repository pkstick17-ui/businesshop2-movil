import 'package:flutter/material.dart';

import '../modelos/categoria.dart';
import '../servicios/sesion.dart';
import 'view_buscar.dart';
import 'view_emergencias.dart';
import 'view_iniciar_sesion.dart';
import 'view_inicio.dart';
import 'view_perfil.dart';
import 'view_publicar_producto.dart';
import 'widgets/barra_navegacion.dart';
import 'widgets/boton_publicar.dart';
import 'widgets/hoja_publicar.dart';

/// Pantalla base: contiene la barra inferior, el botón "+" y
/// cambia el contenido según la pestaña elegida.
class ViewPrincipal extends StatefulWidget {
  const ViewPrincipal({super.key});

  @override
  State<ViewPrincipal> createState() => _ViewPrincipalState();
}

class _ViewPrincipalState extends State<ViewPrincipal> {
  static const int _inicio = 0;
  static const int _buscar = 1;
  static const int _emergencias = 2;
  static const int _perfil = 3;

  int _indice = _inicio;

  /// Categoría con la que se abre la pestaña Buscar.
  String _categoriaBuscar = Categoria.idTodos;

  void _cambiarPestana(int indice) {
    setState(() {
      _indice = indice;
      if (indice == _buscar) _categoriaBuscar = Categoria.idTodos;
    });
  }

  /// Desde Inicio: abre Buscar ya filtrado por una categoría.
  void _irABuscar(String categoriaId) {
    setState(() {
      _categoriaBuscar = categoriaId;
      _indice = _buscar;
    });
  }

  /// Botón "+": con sesión abre el formulario; sin sesión pide iniciarla.
  void _publicar() {
    if (Sesion.activa) {
      ViewPublicarProducto.abrir(context);
      return;
    }
    mostrarHojaPublicar(
      context,
      alIniciarSesion: () async {
        final bool entro = await ViewIniciarSesion.abrir(context);
        if (!mounted) return;
        if (entro) await ViewPublicarProducto.abrir(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Si el teclado está abierto escondemos el botón "+" para que no estorbe.
    final bool tecladoAbierto = MediaQuery.viewInsetsOf(context).bottom > 0;

    // Botón "atrás" del celular: si no estás en Inicio, primero regresa a
    // Inicio; si ya estás en Inicio, sale de la app.
    return PopScope(
      canPop: _indice == _inicio,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _cambiarPestana(_inicio);
      },
      child: Scaffold(
        body: _pagina(),
        bottomNavigationBar: BarraNavegacion(
          indiceActual: _indice,
          alSeleccionar: _cambiarPestana,
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: tecladoAbierto
            ? null
            : BotonPublicar(onPressed: _publicar),
      ),
    );
  }

  Widget _pagina() {
    switch (_indice) {
      case _buscar:
        return ViewBuscar(
          // La key hace que Buscar se reinicie si cambia la categoría inicial.
          key: ValueKey(_categoriaBuscar),
          categoriaInicial: _categoriaBuscar,
          alRegresar: () => _cambiarPestana(_inicio),
        );
      case _emergencias:
        return const ViewEmergencias();
      case _perfil:
        return const ViewPerfil();
      default:
        return ViewInicio(alBuscar: _irABuscar);
    }
  }
}
