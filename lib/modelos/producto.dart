import '../utilidades/texto.dart';
import 'negocio.dart';

/// Producto (tabla `productos`).
class Producto {
  final int id;
  final int negocioId;
  final String nombre;
  final String emoji;
  final double precio;
  final String unidad;

  /// Ruta de la foto tomada con la cámara (null si no tiene foto).
  final String? foto;

  /// true si lo publicó el usuario desde este celular.
  final bool esPropio;

  /// Fecha de publicación en formato ISO 8601.
  final String creadoEn;

  const Producto({
    required this.id,
    required this.negocioId,
    required this.nombre,
    required this.emoji,
    required this.precio,
    required this.unidad,
    this.foto,
    this.esPropio = false,
    this.creadoEn = '2026-11-01',
  });

  /// Negocio que vende este producto.
  Negocio? get negocio => Negocio.porId(negocioId);

  /// La categoría del producto es la misma que la de su negocio.
  String get categoriaId => negocio?.categoriaId ?? '';

  // ---------------------------------------------------------------------------
  // Conversión con la base de datos
  // ---------------------------------------------------------------------------

  factory Producto.fromMap(Map<String, Object?> fila) {
    return Producto(
      id: fila['id'] as int,
      negocioId: fila['negocio_id'] as int,
      nombre: fila['nombre'] as String,
      emoji: fila['emoji'] as String,
      precio: (fila['precio'] as num).toDouble(),
      unidad: fila['unidad'] as String,
      foto: fila['foto'] as String?,
      esPropio: fila['es_propio'] == 1,
      creadoEn: fila['creado_en'] as String,
    );
  }

  /// Sin la columna `id`, para que SQLite la genere (AUTOINCREMENT).
  Map<String, Object?> toMapSinId() => {
        'negocio_id': negocioId,
        'nombre': nombre,
        'nombre_busqueda': normalizar(nombre),
        'emoji': emoji,
        'precio': precio,
        'unidad': unidad,
        'foto': foto,
        'estado': 'PUBLICADA',
        'es_propio': esPropio ? 1 : 0,
        'creado_en': creadoEn,
      };

  Map<String, Object?> toMap() => {'id': id, ...toMapSinId()};

  // ---------------------------------------------------------------------------
  // Copia en memoria de la tabla
  // ---------------------------------------------------------------------------

  static List<Producto> _cache = [];

  static void cargar(List<Producto> lista) => _cache = lista;

  static List<Producto> all() => _cache;

  static List<Producto> porMunicipio(int municipioId) {
    return _cache.where((p) => p.negocio?.municipioId == municipioId).toList();
  }

  static List<Producto> porNegocio(int negocioId) {
    return _cache.where((p) => p.negocioId == negocioId).toList();
  }

  /// Productos que publicó el usuario en este celular.
  static List<Producto> propios() => _cache.where((p) => p.esPropio).toList();
}
