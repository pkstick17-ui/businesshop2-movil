import 'package:flutter/material.dart';

import '../datos/repositorio.dart';
import '../estado/app_estado.dart';
import '../modelos/categoria.dart';
import '../modelos/municipio.dart';
import '../modelos/negocio.dart';
import '../modelos/orden_busqueda.dart';
import '../modelos/producto.dart';
import '../tema/colores.dart';
import '../tema/tipografia.dart';
import 'widgets/boton_principal.dart';
import 'widgets/chip_categoria.dart';
import 'widgets/estado_vacio.dart';
import 'widgets/item_negocio.dart';
import 'widgets/item_producto.dart';

/// Pestaña Buscar: buscador + pestañas Productos / Negocios + chips de categoría.
class ViewBuscar extends StatefulWidget {
  final String categoriaInicial;
  final VoidCallback alRegresar;

  const ViewBuscar({
    super.key,
    this.categoriaInicial = Categoria.idTodos,
    required this.alRegresar,
  });

  @override
  State<ViewBuscar> createState() => _ViewBuscarState();
}

class _ViewBuscarState extends State<ViewBuscar> {
  final TextEditingController _controlador = TextEditingController();
  late String _categoria;
  OrdenBusqueda _orden = OrdenBusqueda.relevancia;
  bool _soloAbiertos = false;

  // Resultados de la última consulta a la base de datos.
  List<Producto> _productos = [];
  List<Negocio> _negocios = [];
  bool _cargando = true;
  int _consulta = 0;

  @override
  void initState() {
    super.initState();
    _categoria = widget.categoriaInicial;
    // Se vuelve a consultar si cambia el municipio o los datos (nuevo producto).
    AppEstado.municipio.addListener(_consultar);
    Repositorio.cambios.addListener(_consultar);
    _consultar();
  }

  @override
  void dispose() {
    AppEstado.municipio.removeListener(_consultar);
    Repositorio.cambios.removeListener(_consultar);
    _controlador.dispose();
    super.dispose();
  }

  /// Consulta SQLite con los filtros actuales (SELECT con JOIN, LIKE y ORDER BY).
  Future<void> _consultar() async {
    final int numero = ++_consulta;
    final Municipio? municipio = AppEstado.municipio.value;
    List<Producto> productos = [];
    List<Negocio> negocios = [];
    if (municipio != null) {
      productos = await Repositorio.buscarProductos(
        municipioId: municipio.id,
        texto: _controlador.text,
        categoriaId: _categoria,
        soloAbiertos: _soloAbiertos,
        orden: _orden,
      );
      negocios = await Repositorio.buscarNegocios(
        municipioId: municipio.id,
        texto: _controlador.text,
        categoriaId: _categoria,
        soloAbiertos: _soloAbiertos,
        ordenarPorNombre: _orden == OrdenBusqueda.nombre,
      );
    } else {
      await Future<void>.value();
    }
    // Si mientras tanto se escribió otra letra, se ignora esta respuesta vieja.
    if (!mounted || numero != _consulta) return;
    setState(() {
      _productos = productos;
      _negocios = negocios;
      _cargando = false;
    });
  }

  int get _filtrosActivos {
    int total = 0;
    if (_orden != OrdenBusqueda.relevancia) total++;
    if (_soloAbiertos) total++;
    return total;
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: ValueListenableBuilder<Municipio?>(
        valueListenable: AppEstado.municipio,
        builder: (context, municipio, child) {
          return Scaffold(
            appBar: AppBar(
              toolbarHeight: 80,
              titleSpacing: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, size: 28),
                onPressed: widget.alRegresar,
              ),
              title: Padding(
                padding: const EdgeInsets.only(right: 16),
                child: _campoBusqueda(municipio),
              ),
              // Pestaña activa en Blue (enlace activo), inactiva en Muted.
              bottom: TabBar(
                labelColor: AppColores.blue,
                unselectedLabelColor: AppColores.muted,
                indicatorColor: AppColores.blue,
                indicatorWeight: 3,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: AppColores.border,
                labelStyle: AppTexto.boton,
                unselectedLabelStyle: AppTexto.boton,
                tabs: const [
                  Tab(text: 'Productos'),
                  Tab(text: 'Negocios'),
                ],
              ),
            ),
            body: Column(
              children: [
                _filaChips(),
                Expanded(
                  child: TabBarView(
                    children: [
                      _listaProductos(),
                      _listaNegocios(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Partes de la pantalla
  // ---------------------------------------------------------------------------

  /// Campo de formulario: White con borde Border; foco en Blue.
  Widget _campoBusqueda(Municipio? municipio) {
    return TextField(
      controller: _controlador,
      onChanged: (texto) {
        setState(() {});
        _consultar();
      },
      textInputAction: TextInputAction.search,
      style: AppTexto.cuerpo,
      decoration: InputDecoration(
        hintText: municipio == null
            ? 'Buscar en tu municipio...'
            : 'Buscar en ${municipio.nombre}...',
        hintStyle: AppTexto.cuerpo.copyWith(color: AppColores.muted),
        prefixIcon: const Icon(Icons.search_rounded, size: 24, color: AppColores.muted),
        suffixIcon: _controlador.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close_rounded, color: AppColores.muted),
                onPressed: () {
                  _controlador.clear();
                  setState(() {});
                  _consultar();
                },
              ),
        filled: true,
        fillColor: AppColores.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 12),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: AppColores.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
          borderSide: BorderSide(color: AppColores.blue, width: 2),
        ),
      ),
    );
  }

  Widget _filaChips() {
    return Container(
      height: 62,
      decoration: const BoxDecoration(
        color: AppColores.white,
        border: Border(bottom: BorderSide(color: AppColores.border)),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        children: [
          ChipCategoria(
            texto: _filtrosActivos > 0 ? 'Filtros ($_filtrosActivos)' : 'Filtros',
            icono: Icons.tune_rounded,
            esFiltro: true,
            onTap: _abrirFiltros,
          ),
          const SizedBox(width: 14),
          for (final Categoria c in Categoria.all()) ...[
            ChipCategoria(
              texto: c.nombre,
              emoji: c.emoji,
              seleccionado: c.id == _categoria,
              onTap: () {
                setState(() => _categoria = c.id);
                _consultar();
              },
            ),
            const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }

  Widget _listaProductos() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_productos.isEmpty) {
      return const EstadoVacio(
        emoji: '🔍',
        titulo: 'Todavía no hay productos aquí',
        mensaje: 'Intenta con otro término',
      );
    }
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(top: 10, bottom: 56),
      itemCount: _productos.length,
      itemBuilder: (context, index) => ItemProducto(producto: _productos[index]),
    );
  }

  Widget _listaNegocios() {
    if (_cargando) return const Center(child: CircularProgressIndicator());
    if (_negocios.isEmpty) {
      return const EstadoVacio(
        emoji: '🔍',
        titulo: 'Todavía no hay negocios aquí',
        mensaje: 'Intenta con otro término',
      );
    }
    return ListView.builder(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.only(top: 10, bottom: 56),
      itemCount: _negocios.length,
      itemBuilder: (context, index) => ItemNegocio(negocio: _negocios[index]),
    );
  }

  /// Hoja de "Filtros": ordenar y mostrar solo negocios abiertos.
  Future<void> _abrirFiltros() async {
    OrdenBusqueda orden = _orden;
    bool soloAbiertos = _soloAbiertos;

    final bool? aplicar = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColores.white,
      showDragHandle: true,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        // StatefulBuilder permite redibujar solo la hoja al cambiar opciones.
        return StatefulBuilder(
          builder: (context, setStateHoja) {
            return SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24),
                      child: Text('Ordenar por', style: AppTexto.h3),
                    ),
                    const SizedBox(height: 4),
                    for (final OrdenBusqueda o in OrdenBusqueda.values)
                      ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                        title: Text(
                          o.etiqueta,
                          style: AppTexto.cuerpo.copyWith(
                            color: o == orden ? AppColores.blue : AppColores.ink,
                          ),
                        ),
                        trailing: o == orden
                            ? const Icon(Icons.check_rounded, color: AppColores.blue)
                            : null,
                        onTap: () => setStateHoja(() => orden = o),
                      ),
                    const Divider(height: 16),
                    SwitchListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                      title: const Text('Solo negocios abiertos', style: AppTexto.cuerpo),
                      value: soloAbiertos,
                      onChanged: (valor) => setStateHoja(() => soloAbiertos = valor),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColores.navy,
                                minimumSize: const Size.fromHeight(54),
                                side: const BorderSide(color: AppColores.border),
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.all(Radius.circular(14)),
                                ),
                                textStyle: AppTexto.boton,
                              ),
                              onPressed: () => setStateHoja(() {
                                orden = OrdenBusqueda.relevancia;
                                soloAbiertos = false;
                              }),
                              child: const Text('Limpiar'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: BotonPrincipal(
                              texto: 'Aplicar',
                              onPressed: () => Navigator.pop(context, true),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (!mounted) return;
    if (aplicar == true) {
      setState(() {
        _orden = orden;
        _soloAbiertos = soloAbiertos;
      });
      _consultar();
    }
  }
}
