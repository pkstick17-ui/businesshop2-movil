import '../utilidades/texto.dart';
import 'categoria.dart';

/// Negocio (tabla `negocios`).
class Negocio {
  final int id;
  final int municipioId;
  final String nombre;
  final String categoriaId;
  final String emoji;
  final String descripcion;
  final String direccion;
  final String horario;
  final bool abierto;
  final String telefono;

  const Negocio({
    required this.id,
    required this.municipioId,
    required this.nombre,
    required this.categoriaId,
    required this.emoji,
    required this.descripcion,
    required this.direccion,
    required this.horario,
    required this.abierto,
    required this.telefono,
  });

  Categoria get categoria => Categoria.porId(categoriaId);

  // ---------------------------------------------------------------------------
  // Conversión con la base de datos
  // ---------------------------------------------------------------------------

  factory Negocio.fromMap(Map<String, Object?> fila) {
    return Negocio(
      id: fila['id'] as int,
      municipioId: fila['municipio_id'] as int,
      nombre: fila['nombre'] as String,
      categoriaId: fila['categoria_id'] as String,
      emoji: fila['emoji'] as String,
      descripcion: fila['descripcion'] as String,
      direccion: fila['direccion'] as String,
      horario: fila['horario'] as String,
      // SQLite no tiene tipo booleano: se guarda 1 o 0.
      abierto: fila['abierto'] == 1,
      telefono: fila['telefono'] as String,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'municipio_id': municipioId,
        'categoria_id': categoriaId,
        'nombre': nombre,
        // Nombre sin acentos y en minúsculas para buscar con LIKE.
        'nombre_busqueda': normalizar(nombre),
        'emoji': emoji,
        'descripcion': descripcion,
        'direccion': direccion,
        'horario': horario,
        'telefono': telefono,
        'abierto': abierto ? 1 : 0,
        'estado': 'PUBLICADA',
      };

  // ---------------------------------------------------------------------------
  // Copia en memoria de la tabla
  // ---------------------------------------------------------------------------

  static List<Negocio> _cache = [];

  static void cargar(List<Negocio> lista) => _cache = lista;

  static List<Negocio> all() => _cache;

  static List<Negocio> porMunicipio(int municipioId) {
    return _cache.where((n) => n.municipioId == municipioId).toList();
  }

  static Negocio? porId(int id) {
    for (final Negocio n in _cache) {
      if (n.id == id) return n;
    }
    return null;
  }
}
