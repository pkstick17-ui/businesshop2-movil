import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../modelos/categoria.dart';
import '../modelos/contacto_emergencia.dart';
import '../modelos/municipio.dart';
import '../modelos/negocio.dart';
import '../modelos/producto.dart';
import 'semillas.dart';

/// Crea y abre la base de datos SQLite local de BusineSSHOP2 (paquete sqflite).
///
/// El archivo vive dentro del almacenamiento privado de la app
/// (/data/data/<paquete>/databases/), al que otras apps no tienen acceso.
class BaseDatos {
  static const String nombreArchivo = 'businesshop2.db';

  /// Si cambia el esquema, se sube la versión y se agrega la migración en
  /// [_actualizar].
  static const int version = 1;

  static Future<Database> abrir() async {
    final String ruta = p.join(await getDatabasesPath(), nombreArchivo);
    return openDatabase(
      ruta,
      version: version,
      // SQLite trae las llaves foráneas apagadas: se activan en cada conexión.
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await _crearTablas(db);
        await _insertarSemillas(db);
      },
      onUpgrade: _actualizar,
    );
  }

  /// Esquema de la base de datos (modelo relacional).
  static Future<void> _crearTablas(Database db) async {
    await db.execute('''
      CREATE TABLE municipios (
        id        INTEGER PRIMARY KEY,
        nombre    TEXT    NOT NULL UNIQUE,
        estado    TEXT    NOT NULL,
        latitud   REAL    NOT NULL,
        longitud  REAL    NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE categorias (
        id      TEXT PRIMARY KEY,
        nombre  TEXT NOT NULL,
        emoji   TEXT NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE negocios (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        municipio_id     INTEGER NOT NULL REFERENCES municipios(id),
        categoria_id     TEXT    NOT NULL REFERENCES categorias(id),
        nombre           TEXT    NOT NULL,
        nombre_busqueda  TEXT    NOT NULL,
        emoji            TEXT    NOT NULL,
        descripcion      TEXT    NOT NULL,
        direccion        TEXT    NOT NULL,
        horario          TEXT    NOT NULL,
        telefono         TEXT    NOT NULL,
        abierto          INTEGER NOT NULL DEFAULT 1 CHECK (abierto IN (0, 1)),
        estado           TEXT    NOT NULL DEFAULT 'PUBLICADA'
      )''');

    await db.execute('''
      CREATE TABLE productos (
        id               INTEGER PRIMARY KEY AUTOINCREMENT,
        negocio_id       INTEGER NOT NULL REFERENCES negocios(id) ON DELETE CASCADE,
        nombre           TEXT    NOT NULL,
        nombre_busqueda  TEXT    NOT NULL,
        emoji            TEXT    NOT NULL,
        precio           REAL    NOT NULL CHECK (precio >= 0),
        unidad           TEXT    NOT NULL,
        foto             TEXT,
        estado           TEXT    NOT NULL DEFAULT 'PUBLICADA',
        es_propio        INTEGER NOT NULL DEFAULT 0 CHECK (es_propio IN (0, 1)),
        creado_en        TEXT    NOT NULL
      )''');

    await db.execute('''
      CREATE TABLE contactos_emergencia (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        municipio_id   INTEGER REFERENCES municipios(id),
        nombre         TEXT    NOT NULL,
        descripcion    TEXT    NOT NULL,
        telefono       TEXT    NOT NULL,
        emoji          TEXT    NOT NULL,
        es_emergencia  INTEGER NOT NULL CHECK (es_emergencia IN (0, 1)),
        orden          INTEGER NOT NULL
      )''');

    // Preferencias de la app (por ejemplo, el último municipio elegido).
    await db.execute('''
      CREATE TABLE ajustes (
        clave  TEXT PRIMARY KEY,
        valor  TEXT NOT NULL
      )''');

    // Índices para que las búsquedas por municipio y negocio sean rápidas.
    await db.execute('CREATE INDEX idx_negocios_municipio ON negocios(municipio_id)');
    await db.execute('CREATE INDEX idx_productos_negocio ON productos(negocio_id)');
    await db.execute('CREATE INDEX idx_contactos_municipio ON contactos_emergencia(municipio_id)');
  }

  /// Datos iniciales, insertados en un solo lote (batch).
  static Future<void> _insertarSemillas(Database db) async {
    final Batch lote = db.batch();
    for (final Municipio m in Semillas.municipios) {
      lote.insert('municipios', m.toMap());
    }
    for (final Categoria c in Categoria.reales()) {
      lote.insert('categorias', c.toMap());
    }
    for (final Negocio n in Semillas.negocios) {
      lote.insert('negocios', n.toMap());
    }
    for (final Producto pr in Semillas.productos) {
      lote.insert('productos', pr.toMap());
    }
    for (final ContactoEmergencia c in Semillas.nacionales) {
      lote.insert('contactos_emergencia', c.toMap());
    }
    for (final Municipio m in Semillas.municipios) {
      for (final ContactoEmergencia c in Semillas.locales(m)) {
        lote.insert('contactos_emergencia', c.toMap());
      }
    }
    await lote.commit(noResult: true);
  }

  /// Migraciones de versiones futuras del esquema.
  static Future<void> _actualizar(Database db, int anterior, int nueva) async {
    // Ejemplo para la versión 2:
    // if (anterior < 2) {
    //   await db.execute('ALTER TABLE negocios ADD COLUMN whatsapp TEXT');
    // }
  }
}
