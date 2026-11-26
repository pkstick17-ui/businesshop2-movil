import '../utilidades/texto.dart';

/// Municipio (tabla `municipios`).
/// La latitud y longitud de la cabecera municipal sirven para sugerir el
/// municipio más cercano con el GPS.
class Municipio {
  final int id;
  final String nombre;
  final String estado;
  final double latitud;
  final double longitud;

  const Municipio({
    required this.id,
    required this.nombre,
    required this.estado,
    required this.latitud,
    required this.longitud,
  });

  // ---------------------------------------------------------------------------
  // Conversión con la base de datos (fila <-> objeto)
  // ---------------------------------------------------------------------------

  factory Municipio.fromMap(Map<String, Object?> fila) {
    return Municipio(
      id: fila['id'] as int,
      nombre: fila['nombre'] as String,
      estado: fila['estado'] as String,
      latitud: (fila['latitud'] as num).toDouble(),
      longitud: (fila['longitud'] as num).toDouble(),
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'nombre': nombre,
        'estado': estado,
        'latitud': latitud,
        'longitud': longitud,
      };

  // ---------------------------------------------------------------------------
  // Copia en memoria de la tabla (la llena el Repositorio al iniciar la app)
  // ---------------------------------------------------------------------------

  static List<Municipio> _cache = [];

  static void cargar(List<Municipio> lista) => _cache = lista;

  static List<Municipio> all() => _cache;

  static Municipio? porId(int id) {
    for (final Municipio m in _cache) {
      if (m.id == id) return m;
    }
    return null;
  }

  /// Busca municipios cuyo nombre contenga el texto (sin importar acentos).
  static List<Municipio> buscar(String texto) {
    final String busqueda = normalizar(texto);
    if (busqueda.isEmpty) return [];
    return _cache.where((m) => normalizar(m.nombre).contains(busqueda)).toList();
  }
}
