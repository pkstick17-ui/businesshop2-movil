import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../estado/app_estado.dart';
import '../modelos/categoria.dart';
import '../modelos/contacto_emergencia.dart';
import '../modelos/municipio.dart';
import '../modelos/negocio.dart';
import '../modelos/orden_busqueda.dart';
import '../modelos/producto.dart';
import '../utilidades/texto.dart';
import 'base_datos.dart';
import 'semillas.dart';

/// Único punto de acceso a la base de datos.
/// Las pantallas nunca escriben SQL: llaman a estos métodos.
class Repositorio {
  static Database? _db;

  /// Aumenta cada vez que cambian los datos, para que las pantallas se
  /// vuelvan a dibujar (por ejemplo, al publicar o eliminar un producto).
  static final ValueNotifier<int> cambios = ValueNotifier<int>(0);

  /// true cuando la base de datos ya está abierta.
  static bool get lista => _db != null;

  /// Abre la BD, carga los catálogos y recupera el último municipio elegido.
  static Future<void> iniciar() async {
    _db = await BaseDatos.abrir();
    await cargarCatalogos();
    final String? idGuardado = await leerAjuste('municipio_id');
    if (idGuardado != null) {
      AppEstado.municipio.value = Municipio.porId(int.parse(idGuardado));
    }
  }

  /// Sin base de datos (pruebas automáticas o si la BD no se pudo abrir):
  /// usa los datos iniciales directamente en memoria.
  static void usarSemillasEnMemoria() {
    _db = null;
    Municipio.cargar(List.of(Semillas.municipios));
    Negocio.cargar(List.of(Semillas.negocios));
    Producto.cargar(List.of(Semillas.productos));
  }

  /// Copia las tablas principales a memoria (SELECT).
  static Future<void> cargarCatalogos() async {
    final Database db = _db!;
    final List<Map<String, Object?>> municipios =
        await db.query('municipios', orderBy: 'id');
    final List<Map<String, Object?>> negocios = await db.query(
      'negocios',
      where: 'estado = ?',
      whereArgs: ['PUBLICADA'],
      orderBy: 'id',
    );
    final List<Map<String, Object?>> productos = await db.query(
      'productos',
      where: 'estado = ?',
      whereArgs: ['PUBLICADA'],
      orderBy: 'id',
    );
    Municipio.cargar(municipios.map(Municipio.fromMap).toList());
    Negocio.cargar(negocios.map(Negocio.fromMap).toList());
    Producto.cargar(productos.map(Producto.fromMap).toList());
    cambios.value++;
  }

  // ---------------------------------------------------------------------------
  // Búsquedas (consultas con parámetros "?" para evitar inyección SQL)
  // ---------------------------------------------------------------------------

  /// Escapa los comodines de LIKE (% y _) que pudiera escribir el usuario.
  static String _patronLike(String texto) {
    final String limpio = normalizar(texto)
        .replaceAll(r'\', r'\\')
        .replaceAll('%', r'\%')
        .replaceAll('_', r'\_');
    return '%$limpio%';
  }

  static Future<List<Producto>> buscarProductos({
    required int municipioId,
    String texto = '',
    String categoriaId = Categoria.idTodos,
    bool soloAbiertos = false,
    OrdenBusqueda orden = OrdenBusqueda.relevancia,
  }) async {
    final Database? db = _db;
    if (db == null) return _buscarProductosEnMemoria(municipioId, texto, categoriaId, soloAbiertos, orden);

    final List<String> condiciones = ['n.municipio_id = ?', 'p.estado = ?'];
    final List<Object?> argumentos = [municipioId, 'PUBLICADA'];
    if (normalizar(texto).isNotEmpty) {
      condiciones.add(r"(p.nombre_busqueda LIKE ? ESCAPE '\' OR n.nombre_busqueda LIKE ? ESCAPE '\')");
      argumentos.addAll([_patronLike(texto), _patronLike(texto)]);
    }
    if (categoriaId != Categoria.idTodos) {
      condiciones.add('n.categoria_id = ?');
      argumentos.add(categoriaId);
    }
    if (soloAbiertos) condiciones.add('n.abierto = 1');

    final List<Map<String, Object?>> filas = await db.rawQuery(
      'SELECT p.* FROM productos p '
      'INNER JOIN negocios n ON n.id = p.negocio_id '
      'WHERE ${condiciones.join(' AND ')} '
      'ORDER BY ${orden.sql}',
      argumentos,
    );
    return filas.map(Producto.fromMap).toList();
  }

  static Future<List<Negocio>> buscarNegocios({
    required int municipioId,
    String texto = '',
    String categoriaId = Categoria.idTodos,
    bool soloAbiertos = false,
    bool ordenarPorNombre = false,
  }) async {
    final Database? db = _db;
    if (db == null) {
      final String t = normalizar(texto);
      final List<Negocio> lista = Negocio.porMunicipio(municipioId).where((n) {
        if (categoriaId != Categoria.idTodos && n.categoriaId != categoriaId) return false;
        if (soloAbiertos && !n.abierto) return false;
        return t.isEmpty || normalizar(n.nombre).contains(t) || normalizar(n.descripcion).contains(t);
      }).toList();
      if (ordenarPorNombre) lista.sort((a, b) => normalizar(a.nombre).compareTo(normalizar(b.nombre)));
      return lista;
    }

    final List<String> condiciones = ['municipio_id = ?', 'estado = ?'];
    final List<Object?> argumentos = [municipioId, 'PUBLICADA'];
    if (normalizar(texto).isNotEmpty) {
      condiciones.add(r"nombre_busqueda LIKE ? ESCAPE '\'");
      argumentos.add(_patronLike(texto));
    }
    if (categoriaId != Categoria.idTodos) {
      condiciones.add('categoria_id = ?');
      argumentos.add(categoriaId);
    }
    if (soloAbiertos) condiciones.add('abierto = 1');

    final List<Map<String, Object?>> filas = await db.query(
      'negocios',
      where: condiciones.join(' AND '),
      whereArgs: argumentos,
      orderBy: ordenarPorNombre ? 'nombre_busqueda ASC' : 'id',
    );
    return filas.map(Negocio.fromMap).toList();
  }

  static List<Producto> _buscarProductosEnMemoria(
      int municipioId, String texto, String categoriaId, bool soloAbiertos, OrdenBusqueda orden) {
    final String t = normalizar(texto);
    final List<Producto> lista = Producto.porMunicipio(municipioId).where((p) {
      final Negocio? n = p.negocio;
      if (categoriaId != Categoria.idTodos && p.categoriaId != categoriaId) return false;
      if (soloAbiertos && !(n?.abierto ?? false)) return false;
      return t.isEmpty || normalizar(p.nombre).contains(t) || normalizar(n?.nombre ?? '').contains(t);
    }).toList();
    switch (orden) {
      case OrdenBusqueda.precioMenor:
        lista.sort((a, b) => a.precio.compareTo(b.precio));
      case OrdenBusqueda.precioMayor:
        lista.sort((a, b) => b.precio.compareTo(a.precio));
      case OrdenBusqueda.nombre:
        lista.sort((a, b) => normalizar(a.nombre).compareTo(normalizar(b.nombre)));
      case OrdenBusqueda.relevancia:
        break;
    }
    return lista;
  }

  /// Contactos locales del municipio más los nacionales (municipio_id NULL).
  static Future<List<ContactoEmergencia>> contactos(int municipioId) async {
    final Database? db = _db;
    if (db == null) return Semillas.contactosDe(municipioId);
    final List<Map<String, Object?>> filas = await db.query(
      'contactos_emergencia',
      where: 'municipio_id = ? OR municipio_id IS NULL',
      whereArgs: [municipioId],
      orderBy: 'es_emergencia DESC, orden ASC',
    );
    return filas.map(ContactoEmergencia.fromMap).toList();
  }

  // ---------------------------------------------------------------------------
  // Escritura: INSERT y DELETE
  // ---------------------------------------------------------------------------

  /// Guarda un producto nuevo y devuelve el id que le asignó SQLite.
  static Future<int> insertarProducto(Producto producto) async {
    final int id = await _db!.insert('productos', producto.toMapSinId());
    await cargarCatalogos();
    return id;
  }

  /// Elimina un producto propio y su foto.
  /// La condición "es_propio = 1" impide borrar productos de otros negocios.
  static Future<void> eliminarProducto(Producto producto) async {
    await _db!.delete(
      'productos',
      where: 'id = ? AND es_propio = 1',
      whereArgs: [producto.id],
    );
    final String? ruta = producto.foto;
    if (ruta != null) {
      final File archivo = File(ruta);
      if (await archivo.exists()) await archivo.delete();
    }
    await cargarCatalogos();
  }

  // ---------------------------------------------------------------------------
  // Ajustes (clave-valor)
  // ---------------------------------------------------------------------------

  static Future<void> guardarAjuste(String clave, String valor) async {
    final Database? db = _db;
    if (db == null) return;
    await db.insert(
      'ajustes',
      {'clave': clave, 'valor': valor},
      conflictAlgorithm: ConflictAlgorithm.replace, // INSERT OR REPLACE
    );
  }

  static Future<String?> leerAjuste(String clave) async {
    final Database? db = _db;
    if (db == null) return null;
    final List<Map<String, Object?>> filas = await db.query(
      'ajustes',
      columns: ['valor'],
      where: 'clave = ?',
      whereArgs: [clave],
      limit: 1,
    );
    return filas.isEmpty ? null : filas.first['valor'] as String?;
  }
}
